local Settings = require("core/data/settings")
local TradingPostUI = require("core/ui/tradingpost")

local WelcomeDialog = {}
WelcomeDialog.__index = WelcomeDialog

local DIALOG_WIDTH = 600
local DIALOG_HEIGHT = 800

function WelcomeDialog.new(parent, options)
    options = options or {}

    local self = setmetatable({}, WelcomeDialog)

    self.onClose = options.onClose

    self:build(parent)

    return self
end

function WelcomeDialog:build(parent)
    self.dialog = prettyui.Dialog.new(parent, {
        categoryID = "auto",
        title = "Welcome to POF Trading Post",
        width = DIALOG_WIDTH,
        height = DIALOG_HEIGHT,
        hideCloseButton = true,
        content = function(window)
            -- TODO: welcome content
            window:AddText({ text = "Welcome!" })

            window:AddDivider({ size = 10 })
            window:AddText({ text = "This is a placeholder for the welcome content." })

        end,

        actions = {
            {
                label = "Refuse(Close)",
                variant = "negative",
                onClick = function()
                    self:destroy()
                end
            },

            {
                label = "Got it",
                variant = "positive",
                onClick = function()
                    Settings.set("seenWelcomeDialog", true)
                    TradingPostUI.toggle()
                    self:destroy()
                end
            },
        },
    })
end

function WelcomeDialog:isOpen()
    return self.dialog ~= nil and not self.dialog.closed
end

function WelcomeDialog:destroy()
    if not self:isOpen() then return end

    pcall(function() self.dialog:Destroy() end)
    self.dialog = nil

    if self.onClose ~= nil then self.onClose() end
end

return WelcomeDialog