local BaseHandler = require("api_handlers.base")
local json = require("json")
local koutil = require("util")
local logger = require("logger")

local groqHandler = BaseHandler:new()
local next_key_index = 1

local function getApiKeys(groq_settings)
    local keys = {}
    if type(groq_settings.api_keys) == "table" then
        for _, key in ipairs(groq_settings.api_keys) do
            if type(key) == "string" and key ~= "" then
                table.insert(keys, key)
            end
        end
    elseif type(groq_settings.api_key) == "string" and groq_settings.api_key ~= "" then
        table.insert(keys, groq_settings.api_key)
    end
    return keys
end

local function shouldTryNextKey(code, response)
    if code == 401 or code == 403 or code == 429 then
        return true
    end
    response = tostring(response or ""):lower()
    return response:find("rate") or response:find("quota") or
        response:find("limit") or response:find("exceeded") or
        response:find("authentication")
end

local function nextApiKey(api_keys)
    local key = api_keys[next_key_index]
    next_key_index = (next_key_index % #api_keys) + 1
    return key
end

function groqHandler:query(message_history, groq_settings)
    local api_keys = getApiKeys(groq_settings)
    if #api_keys == 0 then
        return nil, "Missing Groq API key"
    end

    if type(groq_settings.system_prompt) == "string" and groq_settings.system_prompt ~= "" then
        local messages = { { role = "system", content = groq_settings.system_prompt } }
        for _, message in ipairs(message_history) do
            table.insert(messages, message)
        end
        message_history = messages
    end

    local requestBodyTable = {
        model = groq_settings.model,
        messages = message_history,
    }

    -- Handle reasoning tokens configuration
    if groq_settings.additional_parameters then
        --- available req body args: https://console.groq.com/docs/api-reference
        for _, option in ipairs({"temperature", "top_p", "max_completion_tokens", "max_tokens", 
                                    "reasoning_effort", "reasoning_format", "search_settings", "stream"}) do
            if groq_settings.additional_parameters[option] then
                requestBodyTable[option] = groq_settings.additional_parameters[option]
            end
        end
    end

    if requestBodyTable.stream then
        local requestBody = json.encode(requestBodyTable)
        local headers = {
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. nextApiKey(api_keys)
        }
        -- For streaming responses, we need to handle the response differently
        headers["Accept"] = "text/event-stream"
        return self:backgroundRequest(groq_settings.base_url, headers, requestBody)
    end

    local requestBody = json.encode(requestBodyTable)
    local last_code, last_response
    for _ = 1, #api_keys do
        local headers = {
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. nextApiKey(api_keys)
        }
        local status, code, response = self:makeRequest(groq_settings.base_url, headers, requestBody)
        last_code, last_response = code, response
    if status then
        local success, responseData = pcall(json.decode, response)
        if success then
            local content = koutil.tableGetValue(responseData, "choices", 1, "message", "content")
            if content then return content end
        end
        
        -- server response error message
        logger.warn("API Error", code, response)
        if success then
            local err_msg = koutil.tableGetValue(responseData, "error", "message")
            if err_msg then return nil, err_msg end
        end
    end
    
    if code == BaseHandler.CODE_CANCELLED then
        return nil, response
    end
        if not shouldTryNextKey(code, response) then
            break
        end
        logger.warn("groq API key failed; trying next key", code)
    end
    logger.warn("groq API Error", last_response)
    return nil, "Error: " .. (last_code or "unknown") .. " - " .. last_response
end

return groqHandler
