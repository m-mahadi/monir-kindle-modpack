local InfoMessage = require("ui/widget/infomessage")
local Event = require("ui/event")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local lfs = require("libs/libkoreader-lfs")
local _ = require("gettext")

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

function MonirMode:init()
    self.ui.menu:registerToMainMenu(self)
end

function MonirMode:addToMainMenu(menu_items)
    menu_items.monir_mode = {
        text = _("Monir Mode"),
        sorting_hint = "more_tools",
        sub_item_table = {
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
