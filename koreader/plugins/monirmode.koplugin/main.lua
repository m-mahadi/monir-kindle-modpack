local InfoMessage = require("ui/widget/infomessage")
local Event = require("ui/event")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local PluginLoader = require("pluginloader")
local ButtonDialog = require("ui/widget/buttondialog")
local lfs = require("libs/libkoreader-lfs")
local _ = require("gettext")

local function insertOnce(list, key, index)
    for _, value in ipairs(list) do
        if value == key then return end
    end
    table.insert(list, index, key)
end

insertOnce(require("ui/elements/reader_menu_order").tools, "ask_kindle_ai", 1)
insertOnce(require("ui/elements/reader_menu_order").tools, "kindle_snake", 2)
insertOnce(require("ui/elements/reader_menu_order").tools, "kindle_tictactoe", 3)
insertOnce(require("ui/elements/reader_menu_order").tools, "kindle_sudoku", 4)
insertOnce(require("ui/elements/reader_menu_order").tools, "monir_mode", 5)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "ask_kindle_ai", 1)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "kindle_snake", 2)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "kindle_tictactoe", 3)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "kindle_sudoku", 4)
insertOnce(require("ui/elements/filemanager_menu_order").tools, "monir_mode", 5)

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

local snake_state

local function snakeHas(x, y)
    for _, part in ipairs(snake_state.snake) do
        if part.x == x and part.y == y then return true end
    end
    return false
end

local function placeSnakeFood()
    for _ = 1, 64 do
        local x, y = math.random(1, 8), math.random(1, 8)
        if not snakeHas(x, y) then
            snake_state.food = { x = x, y = y }
            return
        end
    end
    snake_state.over = true
end

local function resetSnake()
    math.randomseed(os.time())
    snake_state = {
        snake = { { x = 4, y = 4 }, { x = 3, y = 4 }, { x = 2, y = 4 } },
        food = { x = 6, y = 4 },
        score = 0,
        over = false,
    }
end

local function drawSnake()
    local rows = {}
    for y = 1, 8 do
        local row = {}
        for x = 1, 8 do
            local cell = "."
            if snake_state.food.x == x and snake_state.food.y == y then cell = "*" end
            for i, part in ipairs(snake_state.snake) do
                if part.x == x and part.y == y then
                    cell = i == 1 and "@" or "o"
                end
            end
            table.insert(row, cell)
        end
        table.insert(rows, table.concat(row, " "))
    end
    local status = snake_state.over and "Game over. Tap New." or "Eat * and avoid walls."
    return _("Snake") .. "\n" .. _("Score") .. ": " .. snake_state.score .. "\n" ..
        table.concat(rows, "\n") .. "\n" .. status
end

local function stepSnake(dx, dy)
    if not snake_state or snake_state.over then resetSnake() end
    local head = snake_state.snake[1]
    local x, y = head.x + dx, head.y + dy
    if x < 1 or x > 8 or y < 1 or y > 8 or snakeHas(x, y) then
        snake_state.over = true
        return
    end
    table.insert(snake_state.snake, 1, { x = x, y = y })
    if x == snake_state.food.x and y == snake_state.food.y then
        snake_state.score = snake_state.score + 1
        placeSnakeFood()
    else
        table.remove(snake_state.snake)
    end
end

local function showSnake()
    if not snake_state then resetSnake() end
    local dialog
    local function move(dx, dy)
        UIManager:close(dialog)
        stepSnake(dx, dy)
        showSnake()
    end
    dialog = ButtonDialog:new{
        title = drawSnake(),
        buttons = {
            { { text = _("Up"), callback = function() move(0, -1) end } },
            {
                { text = _("Left"), callback = function() move(-1, 0) end },
                { text = _("New"), callback = function() UIManager:close(dialog); resetSnake(); showSnake() end },
                { text = _("Right"), callback = function() move(1, 0) end },
            },
            { { text = _("Down"), callback = function() move(0, 1) end } },
            { { text = _("Close"), callback = function() UIManager:close(dialog) end } },
        },
    }
    UIManager:show(dialog)
end

local ttt_state
local ttt_wins = {
    {1, 2, 3}, {4, 5, 6}, {7, 8, 9},
    {1, 4, 7}, {2, 5, 8}, {3, 6, 9},
    {1, 5, 9}, {3, 5, 7},
}

local function resetTicTacToe()
    ttt_state = { board = {}, over = false, status = "Your turn: X" }
end

local function ticTacToeWinner()
    local board = ttt_state.board
    for _, win in ipairs(ttt_wins) do
        local a, b, c = win[1], win[2], win[3]
        if board[a] and board[a] == board[b] and board[a] == board[c] then
            return board[a]
        end
    end
    for i = 1, 9 do
        if not board[i] then return nil end
    end
    return "draw"
end

local function firstWinningMove(mark)
    for i = 1, 9 do
        if not ttt_state.board[i] then
            ttt_state.board[i] = mark
            local winner = ticTacToeWinner()
            ttt_state.board[i] = nil
            if winner == mark then return i end
        end
    end
end

local function ticTacToeAi()
    local move = firstWinningMove("O") or firstWinningMove("X")
    if not move and not ttt_state.board[5] then move = 5 end
    if not move then
        for _, i in ipairs{1, 3, 7, 9, 2, 4, 6, 8} do
            if not ttt_state.board[i] then move = i; break end
        end
    end
    if move then ttt_state.board[move] = "O" end
end

local function finishTicTacToe()
    local winner = ticTacToeWinner()
    if winner == "X" then
        ttt_state.over = true
        ttt_state.status = "You win."
    elseif winner == "O" then
        ttt_state.over = true
        ttt_state.status = "Kindle wins."
    elseif winner == "draw" then
        ttt_state.over = true
        ttt_state.status = "Draw."
    else
        ttt_state.status = "Your turn: X"
    end
end

local function showTicTacToe()
    if not ttt_state then resetTicTacToe() end
    local dialog
    local function tap(i)
        UIManager:close(dialog)
        if not ttt_state.over and not ttt_state.board[i] then
            ttt_state.board[i] = "X"
            finishTicTacToe()
            if not ttt_state.over then
                ticTacToeAi()
                finishTicTacToe()
            end
        end
        showTicTacToe()
    end
    local function cell(i)
        return { text = ttt_state.board[i] or tostring(i), callback = function() tap(i) end }
    end
    dialog = ButtonDialog:new{
        title = _("Tic Tac Toe") .. "\n" .. ttt_state.status,
        buttons = {
            { cell(1), cell(2), cell(3) },
            { cell(4), cell(5), cell(6) },
            { cell(7), cell(8), cell(9) },
            {
                { text = _("New"), callback = function() UIManager:close(dialog); resetTicTacToe(); showTicTacToe() end },
                { text = _("Close"), callback = function() UIManager:close(dialog) end },
            },
        },
    }
    UIManager:show(dialog)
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
        elseif action == "snake" then
            showSnake()
        elseif action == "tictactoe" then
            showTicTacToe()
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
    menu_items.kindle_snake = {
        text = _("Snake"),
        sorting_hint = "tools",
        callback = showSnake,
    }
    menu_items.kindle_tictactoe = {
        text = _("Tic Tac Toe"),
        sorting_hint = "tools",
        callback = showTicTacToe,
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
                text = _("Snake"),
                callback = showSnake,
            },
            {
                text = _("Tic Tac Toe"),
                callback = showTicTacToe,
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
