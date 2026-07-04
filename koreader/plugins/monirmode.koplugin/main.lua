local InfoMessage = require("ui/widget/infomessage")
local Event = require("ui/event")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local PluginLoader = require("pluginloader")
local lfs = require("libs/libkoreader-lfs")
local _ = require("gettext")

local function insertOnce(list, key, index)
    for _, value in ipairs(list) do
        if value == key then return end
    end
    table.insert(list, index, key)
end

insertOnce(require("ui/elements/reader_menu_order").tools, "ask_kindle_ai", 1)
insertOnce(require("ui/elements/reader_menu_order").tools, "kindle_sudoku", 2)
insertOnce(require("ui/elements/reader_menu_order").tools, "monir_mode", 3)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "ask_kindle_ai", 1)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "kindle_sudoku", 2)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "monir_mode", 3)

local MonirMode = WidgetContainer:extend{
    name = "monirmode",
    is_doc_only = false,
}

local function openFolder(ui, path)
    if lfs.attributes(path, "mode") ~= "directory" then
        UIManager:show(InfoMessage:new{ text = "Folder missing: " .. path })
        return
    end
    if ui.file_chooser then
        ui.file_chooser:changeToPath(path)
    else
        ui:onClose()
        ui:showFileManager(path)
    end
end

local function runPluginMethod(plugin_name, method_name, missing_text)
    local plugin = PluginLoader:getPluginInstance(plugin_name)
    if not plugin or not plugin[method_name] then
        UIManager:show(InfoMessage:new{ text = missing_text })
        return
    end
    local ok, err = pcall(function()
        plugin[method_name](plugin)
    end)
    if not ok then
        UIManager:show(InfoMessage:new{ text = tostring(err) })
    end
end

local function runStartupAction()
    local action_path = "/mnt/us/koreader/monir-action.txt"
    local file = io.open(action_path, "r")
    if not file then return end
    local action = file:read("*l")
    file:close()
    os.remove(action_path)

    UIManager:scheduleIn(1, function()
        if action == "ask-ai" then
            runPluginMethod("assistant", "onAskAIQuestion", _("AI Assistant is missing. Restart KOReader."))
        elseif action == "sudoku" then
            runPluginMethod("sudoku", "showGame", _("Sudoku is missing. Restart KOReader."))
        end
    end)
end

function MonirMode:init()
    self.ui.menu:registerToMainMenu(self)
    runStartupAction()
end

function MonirMode:addToMainMenu(menu_items)
    menu_items.ask_kindle_ai = {
        text = _("Ask Kindle AI"),
        sorting_hint = "tools",
        callback = function()
            runPluginMethod("assistant", "onAskAIQuestion", _("AI Assistant is missing. Restart KOReader."))
        end,
    }
    menu_items.kindle_sudoku = {
        text = _("Sudoku"),
        sorting_hint = "tools",
        callback = function()
            runPluginMethod("sudoku", "showGame", _("Sudoku is missing. Restart KOReader."))
        end,
    }
    menu_items.monir_mode = {
        text = _("Monir Mode"),
        sorting_hint = "tools",
        sub_item_table = {
            {
                text = _("Ask Kindle AI"),
                callback = function()
                    runPluginMethod("assistant", "onAskAIQuestion", _("AI Assistant is missing. Restart KOReader."))
                end,
            },
            {
                text = _("Sudoku"),
                callback = function()
                    runPluginMethod("sudoku", "showGame", _("Sudoku is missing. Restart KOReader."))
                end,
            },
            {
                text = _("Books shelf"),
                callback = function()
                    openFolder(self.ui, "/mnt/us/Books")
                end,
            },
            {
                text = _("Exit KOReader"),
                callback = function()
                    self.ui:handleEvent(Event:new("Exit"))
                end,
            },
            {
                text = _("Native Kindle documents"),
                callback = function()
                    openFolder(self.ui, "/mnt/us/documents")
                end,
            },
            {
                text = _("Help, I'm stuck"),
                callback = function()
                    UIManager:show(InfoMessage:new{
                        text = _("Top edge opens the menu.\nBack returns to the shelf.\nMonir Mode > Exit KOReader returns to Kindle."),
                    })
                end,
            },
        },
    }
end

return MonirMode
