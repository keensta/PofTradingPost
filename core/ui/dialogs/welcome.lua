local Settings = require("core/data/settings")
local TradingPostUI = require("core/ui/tradingpost")

local WelcomeDialog = {}
WelcomeDialog.__index = WelcomeDialog

local DIALOG_WIDTH = 600
local DIALOG_HEIGHT = 700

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

			window:AddTitle({
                text = "Introduction",
                alignHorizontal = ui.AlignMode.CENTRE,
            })
            

            window:AddText({
                text = "Welcome to POF Trading Post! This plugin lets you list Player-Owned Farm "
                    .. "animals that can't be sold on the Grand Exchange, so other players can "
                    .. "browse your listings and make offers to buy them.",
            })

            window:AddText({
                text = "No more posting in Discord servers to find a buyer. "
                    .. "Everything happens right here, in game.",
            })

			window:AddDivider()

            window:AddTitle({
				text = "Your Data",
				alignHorizontal = ui.AlignMode.CENTRE,
			})

			window:AddText({
				text = "Listings and offers are stored on the POF Trading Post server at "
					.. "keensta-plugins.fyi "
					.. "It checks for updates every 3 minutes while the interface is open."
                    .. "This is to help reduce any unneeded components running and affecting your play."
                    .. " So check in regularly to see any changes to your listings/offers.",
			})

			window:AddText({
				text = "The first time you use the plugin, the server creates a secret key for your "
					.. "account. It's saved in Settings, and you can use it to link another device. "
					.. "Keep it private, because anyone with your key can manage your listings.",
			})

			window:AddText({
				text = "Other players never see your name while browsing. Names are only shared "
					.. "between the buyer and seller once an offer has been accepted.",
			})

			window:AddText({
				text = "Completed and cancelled listings are deleted after 7 days. Your display "
					.. "name is deleted 2 months after you last used the plugin.",
			})

            window:AddText({
                text = "Of course you're more then welcome to use the Contact page on keensta-plugin.fyi to request"
                    .. " your data to be deleted earlier if that's what you wish."
            })

            
            window:AddText({
                text = "For a more indepth TOS visit the Plugins MOD.io page.",
                colour =  0xAFA27FFF,
                marginTop = 10,
                font = id.Font.MUSEO_SANS_11PT_REGULAR,
            })

           
		end,

		actions = {
			{
				label = "Refuse(Close)",
				variant = "negative",
				onClick = function()
					self:destroy()
				end,
			},

			{
				label = "Got it",
				variant = "positive",
				onClick = function()
					Settings.set("seenWelcomeDialog", true)
					TradingPostUI.toggle()
					self:destroy()
				end,
			},
		},
	})
end

function WelcomeDialog:isOpen()
	return self.dialog ~= nil and not self.dialog.closed
end

function WelcomeDialog:destroy()
	if not self:isOpen() then
		return
	end

	pcall(function()
		self.dialog:Destroy()
	end)
	self.dialog = nil

	if self.onClose ~= nil then
		self.onClose()
	end
end

return WelcomeDialog
