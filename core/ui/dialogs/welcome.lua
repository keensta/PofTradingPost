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

local function addBulletPoint(window, text)
	window:AddText({
		text = "•" .. text,
        marginTop = 4,
        font = id.Font.MUSEO_SANS_13PT_REGULAR,
	})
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
				text = "The plugin only stores information that is needed for it to operate "
					.. "this data is updated/sent/received every 3 minutes while the interface is open. "
					.. "below is a list of data and information the plugin uses and may send."
			})

			addBulletPoint(window, "The server is ran and maintained by keensta and is situated in the UK")
			
			addBulletPoint(window, "On first use the server generates a secret key for you, DO NOT share it")
			addBulletPoint(window, "Display Name is stored against the key and is only shared at the final stage of trades")
			addBulletPoint(window, "Display Name & Secret Key are deleted after 2 months of inactive use")
			addBulletPoint(window, "Completed and Cancelled listings are deleted after 7 days")
			addBulletPoint(window, "Use Contact page on keensta-plugins.fyi to request deletion of data")
			addBulletPoint(window, "Plugin info found at keensta-plugins.fyi")
            
            window:AddText({
                text = "For a more indepth TOS visit the Plugins mod.io page.",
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
