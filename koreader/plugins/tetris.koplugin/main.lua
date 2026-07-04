local Blitbuffer = require("ffi/blitbuffer")
local ButtonTable = require("ui/widget/buttontable")
local Device = require("device")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local InputContainer = require("ui/widget/container/inputcontainer")
local RenderText = require("ui/rendertext")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local Font = require("ui/font")
local _ = require("gettext")
local Screen = Device.screen

local BOARD_W = 10
local BOARD_H = 20

local PIECES = {
    I = {
        { {0, 1}, {1, 1}, {2, 1}, {3, 1} },
        { {2, 0}, {2, 1}, {2, 2}, {2, 3} },
        { {0, 2}, {1, 2}, {2, 2}, {3, 2} },
        { {1, 0}, {1, 1}, {1, 2}, {1, 3} },
    },
    O = {
        { {1, 0}, {2, 0}, {1, 1}, {2, 1} },
        { {1, 0}, {2, 0}, {1, 1}, {2, 1} },
        { {1, 0}, {2, 0}, {1, 1}, {2, 1} },
        { {1, 0}, {2, 0}, {1, 1}, {2, 1} },
    },
    T = {
        { {1, 0}, {0, 1}, {1, 1}, {2, 1} },
        { {1, 0}, {1, 1}, {2, 1}, {1, 2} },
        { {0, 1}, {1, 1}, {2, 1}, {1, 2} },
        { {1, 0}, {0, 1}, {1, 1}, {1, 2} },
    },
    S = {
        { {1, 0}, {2, 0}, {0, 1}, {1, 1} },
        { {1, 0}, {1, 1}, {2, 1}, {2, 2} },
        { {1, 1}, {2, 1}, {0, 2}, {1, 2} },
        { {0, 0}, {0, 1}, {1, 1}, {1, 2} },
    },
    Z = {
        { {0, 0}, {1, 0}, {1, 1}, {2, 1} },
        { {2, 0}, {1, 1}, {2, 1}, {1, 2} },
        { {0, 1}, {1, 1}, {1, 2}, {2, 2} },
        { {1, 0}, {0, 1}, {1, 1}, {0, 2} },
    },
    J = {
        { {0, 0}, {0, 1}, {1, 1}, {2, 1} },
        { {1, 0}, {2, 0}, {1, 1}, {1, 2} },
        { {0, 1}, {1, 1}, {2, 1}, {2, 2} },
        { {1, 0}, {1, 1}, {0, 2}, {1, 2} },
    },
    L = {
        { {2, 0}, {0, 1}, {1, 1}, {2, 1} },
        { {1, 0}, {1, 1}, {1, 2}, {2, 2} },
        { {0, 1}, {1, 1}, {2, 1}, {0, 2} },
        { {0, 0}, {1, 0}, {1, 1}, {1, 2} },
    },
}

local PIECE_ORDER = { "I", "O", "T", "S", "Z", "J", "L" }

local function newEmptyBoard()
    local board = {}
    for y = 1, BOARD_H do
        board[y] = {}
        for x = 1, BOARD_W do
            board[y][x] = false
        end
    end
    return board
end

local function randomPiece()
    return PIECE_ORDER[math.random(1, #PIECE_ORDER)]
end

local function drawCenteredText(bb, x, y, w, h, face, text, color)
    local metrics = RenderText:sizeUtf8Text(0, w, face, text, true, false)
    local text_x = x + math.floor((w - metrics.x) / 2)
    local baseline = y + math.floor((h + metrics.y_top - metrics.y_bottom) / 2)
    RenderText:renderUtf8Text(bb, text_x, baseline, face, text, true, false, color)
end

local TetrisBoardWidget = InputContainer:extend{
    game = nil,
}

function TetrisBoardWidget:init()
    local max_h = math.floor(Screen:getHeight() * 0.58)
    local max_w = math.floor(Screen:getWidth() * 0.82)
    self.cell = math.max(16, math.floor(math.min(max_w / BOARD_W, max_h / BOARD_H)))
    self.dimen = Geom:new{ w = self.cell * BOARD_W, h = self.cell * BOARD_H }
    self.paint_rect = Geom:new{ x = 0, y = 0, w = self.dimen.w, h = self.dimen.h }
    self.overlay_face = Font:getFace("cfont", math.max(26, math.floor(self.cell * 1.25)))
end

function TetrisBoardWidget:refresh()
    local rect = self.paint_rect
    UIManager:setDirty(self, function()
        return "ui", Geom:new{ x = rect.x, y = rect.y, w = rect.w, h = rect.h }
    end)
end

function TetrisBoardWidget:drawCell(bb, col, row, color, inset)
    inset = inset or 1
    local x = self.paint_rect.x + (col - 1) * self.cell
    local y = self.paint_rect.y + (row - 1) * self.cell
    bb:paintRect(x + inset, y + inset, self.cell - inset * 2, self.cell - inset * 2, color)
end

function TetrisBoardWidget:paintTo(bb, x, y)
    self.paint_rect = Geom:new{ x = x, y = y, w = self.dimen.w, h = self.dimen.h }
    bb:paintRect(x, y, self.dimen.w, self.dimen.h, Blitbuffer.COLOR_WHITE)

    for row = 1, BOARD_H do
        for col = 1, BOARD_W do
            local cell_x = x + (col - 1) * self.cell
            local cell_y = y + (row - 1) * self.cell
            bb:paintRect(cell_x, cell_y, self.cell, 1, Blitbuffer.COLOR_GRAY_D)
            bb:paintRect(cell_x, cell_y, 1, self.cell, Blitbuffer.COLOR_GRAY_D)
            if self.game.board[row][col] then
                self:drawCell(bb, col, row, Blitbuffer.COLOR_GRAY_3, 2)
                self:drawCell(bb, col, row, Blitbuffer.COLOR_BLACK, math.floor(self.cell / 4))
            end
        end
    end

    if self.game.current then
        for _, block in ipairs(self.game:getBlocks(self.game.current)) do
            if block.y >= 1 then
                self:drawCell(bb, block.x, block.y, Blitbuffer.COLOR_BLACK, 2)
            end
        end
    end

    local border = Size.line.medium
    bb:paintRect(x, y, self.dimen.w, border, Blitbuffer.COLOR_BLACK)
    bb:paintRect(x, y + self.dimen.h - border, self.dimen.w, border, Blitbuffer.COLOR_BLACK)
    bb:paintRect(x, y, border, self.dimen.h, Blitbuffer.COLOR_BLACK)
    bb:paintRect(x + self.dimen.w - border, y, border, self.dimen.h, Blitbuffer.COLOR_BLACK)

    if self.game.game_over then
        bb:paintRect(x + self.cell, y + self.cell * 8, self.dimen.w - self.cell * 2, self.cell * 3, Blitbuffer.COLOR_WHITE)
        drawCenteredText(bb, x + self.cell, y + self.cell * 8, self.dimen.w - self.cell * 2, self.cell * 3, self.overlay_face, _("Game over"), Blitbuffer.COLOR_BLACK)
    elseif self.game.paused then
        bb:paintRect(x + self.cell, y + self.cell * 8, self.dimen.w - self.cell * 2, self.cell * 3, Blitbuffer.COLOR_WHITE)
        drawCenteredText(bb, x + self.cell, y + self.cell * 8, self.dimen.w - self.cell * 2, self.cell * 3, self.overlay_face, _("Paused"), Blitbuffer.COLOR_BLACK)
    end
end

local TetrisScreen = InputContainer:extend{}

function TetrisScreen:init()
    self.dimen = Geom:new{ x = 0, y = 0, w = Screen:getWidth(), h = Screen:getHeight() }
    self.covers_fullscreen = true
    self.vertical_align = "center"
    if Device:hasKeys() then
        self.key_events.Close = { { Device.input.group.Back } }
    end
    math.randomseed(os.time())
    self.tick_action = function()
        self:onTick()
    end
    self.status_text = TextWidget:new{
        text = "",
        face = Font:getFace("smallinfofont"),
    }
    self.board_widget = TetrisBoardWidget:new{ game = self }
    self:resetGame()
    self:buildLayout()
    self:scheduleTick()
    UIManager:setDirty(self, function()
        return "ui", self.dimen
    end)
end

function TetrisScreen:resetGame()
    self.board = newEmptyBoard()
    self.score = 0
    self.lines = 0
    self.level = 1
    self.paused = false
    self.game_over = false
    self.next_kind = randomPiece()
    self:spawnPiece()
    self:updateStatus()
end

function TetrisScreen:getBlocks(piece)
    local blocks = {}
    for _, point in ipairs(PIECES[piece.kind][piece.rot]) do
        blocks[#blocks + 1] = {
            x = piece.x + point[1],
            y = piece.y + point[2],
        }
    end
    return blocks
end

function TetrisScreen:collides(piece)
    for _, block in ipairs(self:getBlocks(piece)) do
        if block.x < 1 or block.x > BOARD_W or block.y > BOARD_H then
            return true
        end
        if block.y >= 1 and self.board[block.y][block.x] then
            return true
        end
    end
    return false
end

function TetrisScreen:spawnPiece()
    self.current = {
        kind = self.next_kind or randomPiece(),
        x = 4,
        y = 1,
        rot = 1,
    }
    self.next_kind = randomPiece()
    if self:collides(self.current) then
        self.game_over = true
    end
end

function TetrisScreen:tryMove(dx, dy)
    if self.game_over or self.paused then
        return false
    end
    local piece = {
        kind = self.current.kind,
        x = self.current.x + dx,
        y = self.current.y + dy,
        rot = self.current.rot,
    }
    if not self:collides(piece) then
        self.current = piece
        return true
    end
    return false
end

function TetrisScreen:rotatePiece()
    if self.game_over or self.paused then
        return
    end
    local next_rot = self.current.rot + 1
    if next_rot > 4 then next_rot = 1 end
    for _, kick in ipairs{ 0, -1, 1, -2, 2 } do
        local piece = {
            kind = self.current.kind,
            x = self.current.x + kick,
            y = self.current.y,
            rot = next_rot,
        }
        if not self:collides(piece) then
            self.current = piece
            break
        end
    end
    self:refresh()
end

function TetrisScreen:lockPiece()
    for _, block in ipairs(self:getBlocks(self.current)) do
        if block.y >= 1 and block.y <= BOARD_H and block.x >= 1 and block.x <= BOARD_W then
            self.board[block.y][block.x] = true
        end
    end
    self:clearLines()
    self:spawnPiece()
    self:refresh()
end

function TetrisScreen:clearLines()
    local cleared = 0
    local row = BOARD_H
    while row >= 1 do
        local full = true
        for col = 1, BOARD_W do
            if not self.board[row][col] then
                full = false
                break
            end
        end
        if full then
            table.remove(self.board, row)
            local new_row = {}
            for col = 1, BOARD_W do
                new_row[col] = false
            end
            table.insert(self.board, 1, new_row)
            cleared = cleared + 1
        else
            row = row - 1
        end
    end
    if cleared > 0 then
        self.lines = self.lines + cleared
        self.level = math.floor(self.lines / 10) + 1
        local line_score = ({ 100, 300, 500, 800 })[cleared] or (cleared * 200)
        self.score = self.score + line_score * self.level
    end
end

function TetrisScreen:onTick()
    if not self.game_over and not self.paused then
        if not self:tryMove(0, 1) then
            self:lockPiece()
        else
            self:refresh()
        end
    end
    self:scheduleTick()
end

function TetrisScreen:scheduleTick()
    UIManager:unschedule(self.tick_action)
    local delay = math.max(0.28, 0.9 - (self.level - 1) * 0.06)
    UIManager:scheduleIn(delay, self.tick_action)
end

function TetrisScreen:getStatusText()
    local state = ""
    if self.game_over then
        state = "  " .. _("Game over")
    elseif self.paused then
        state = "  " .. _("Paused")
    end
    return _("Score") .. ": " .. self.score ..
        "  " .. _("Lines") .. ": " .. self.lines ..
        "  " .. _("Next") .. ": " .. (self.next_kind or "?") ..
        state
end

function TetrisScreen:updateStatus()
    if self.status_text then
        self.status_text:setText(self:getStatusText())
    end
    if self.pause_button then
        local width = self.pause_button.width
        self.pause_button:setText(self.paused and _("Resume") or _("Pause"), width)
    end
end

function TetrisScreen:refresh()
    self:updateStatus()
    self.board_widget:refresh()
    UIManager:setDirty(self, function()
        return "ui", self.dimen
    end)
end

function TetrisScreen:hardDrop()
    if self.game_over or self.paused then
        return
    end
    while self:tryMove(0, 1) do end
    self.score = self.score + 2
    self:lockPiece()
end

function TetrisScreen:softDrop()
    if self.game_over or self.paused then
        return
    end
    if self:tryMove(0, 1) then
        self.score = self.score + 1
        self:refresh()
    else
        self:lockPiece()
    end
end

function TetrisScreen:togglePause()
    if self.game_over then
        return
    end
    self.paused = not self.paused
    self:refresh()
end

function TetrisScreen:buildLayout()
    local board_frame = FrameContainer:new{
        padding = Size.padding.large,
        margin = Size.margin.default,
        self.board_widget,
    }
    local top_buttons = ButtonTable:new{
        shrink_unneeded_width = true,
        width = math.floor(Screen:getWidth() * 0.9),
        buttons = {
            {
                {
                    text = _("New"),
                    callback = function()
                        self:resetGame()
                        self:refresh()
                    end,
                },
                {
                    id = "pause",
                    text = _("Pause"),
                    callback = function()
                        self:togglePause()
                    end,
                },
                {
                    text = _("Close"),
                    callback = function()
                        self:onClose()
                        UIManager:close(self)
                        UIManager:setDirty(nil, "full")
                    end,
                },
            },
        },
    }
    self.pause_button = top_buttons:getButtonById("pause")

    local controls = ButtonTable:new{
        width = math.floor(Screen:getWidth() * 0.85),
        shrink_unneeded_width = true,
        buttons = {
            {
                {
                    text = _("Rotate"),
                    callback = function()
                        self:rotatePiece()
                    end,
                },
                {
                    text = _("Drop"),
                    callback = function()
                        self:hardDrop()
                    end,
                },
            },
            {
                {
                    text = _("Left"),
                    callback = function()
                        self:tryMove(-1, 0)
                        self:refresh()
                    end,
                },
                {
                    text = _("Down"),
                    callback = function()
                        self:softDrop()
                    end,
                },
                {
                    text = _("Right"),
                    callback = function()
                        self:tryMove(1, 0)
                        self:refresh()
                    end,
                },
            },
        },
    }

    self.layout = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = Size.span.vertical_large },
        top_buttons,
        VerticalSpan:new{ width = Size.span.vertical_large },
        board_frame,
        VerticalSpan:new{ width = Size.span.vertical_large },
        self.status_text,
        VerticalSpan:new{ width = Size.span.vertical_large },
        controls,
        VerticalSpan:new{ width = Size.span.vertical_large },
    }
    self[1] = self.layout
    self:updateStatus()
end

function TetrisScreen:paintTo(bb, x, y)
    self.dimen.x = x
    self.dimen.y = y
    bb:paintRect(x, y, self.dimen.w, self.dimen.h, Blitbuffer.COLOR_WHITE)
    local content_size = self.layout:getSize()
    local offset_x = x + math.floor((self.dimen.w - content_size.w) / 2)
    local offset_y = y
    if self.vertical_align == "center" then
        offset_y = offset_y + math.floor((self.dimen.h - content_size.h) / 2)
    end
    self.layout:paintTo(bb, offset_x, offset_y)
end

function TetrisScreen:onClose()
    UIManager:unschedule(self.tick_action)
    if self.plugin then
        self.plugin:onScreenClosed()
    end
end

local Tetris = WidgetContainer:extend{
    name = "tetris",
    is_doc_only = false,
}

function Tetris:init()
    -- Monir Mode owns the visible launcher so the tools menu stays clean.
end

function Tetris:showGame()
    if self.screen then
        return
    end
    self.screen = TetrisScreen:new{ plugin = self }
    UIManager:show(self.screen)
end

function Tetris:onScreenClosed()
    self.screen = nil
end

return Tetris
