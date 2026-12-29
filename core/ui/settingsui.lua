local Settings = require("core/data/settings")
local PofEvent = require("core/util/pofevent")
local AuthHandler = require("core/handlers/authhandler")

local SettingsUI = {
	view = nil,
}

local SUBSCRIBER_ID = "pofTradingPost_settingsUI"

local ROW_BACKGROUND_COLOURS = { 0x24211EFF, 0x2E2825FF }
local LABEL_COLOUR = 0xE8DCC4FF
local DESCRIPTION_COLOUR = 0xB4A092FF

local CONTROL_WIDTH = 128
local VIEW_PADDING = 14
local CONTROL_GAP = 12
local BESIDE_CONTROL_WIDTH = -(VIEW_PADDING * 2 + CONTROL_WIDTH + CONTROL_GAP)
local CONTROL_OFFSET_Y = -13

local function addRow(view, group, label, description, beside)
	local width = beside and BESIDE_CONTROL_WIDTH or nil

	view:AddText({
		text = label,
		colour = LABEL_COLOUR,
		width = width,
		marginTop = 6,
		marginBottom = 2,
		rowBackgroundGroup = group,
	})

	local descriptionText = view:AddText({
		text = description or "",
		colour = DESCRIPTION_COLOUR,
		width = width,
		rowBackgroundGroup = group,
	})

	return descriptionText
end

local function addRowCheckbox(view, group, text, selected, action, tooltip)
	return view:AddCheckboxButton({
		{ text = text, selected = selected, tooltip = tooltip },
	}, {
		inline = true,
		x = -(CONTROL_WIDTH + VIEW_PADDING),
		xAnchor = 1,
		offsetY = CONTROL_OFFSET_Y,
		width = CONTROL_WIDTH,
		rowBackgroundGroup = group,
		onChange = function(_, _, _, isSelected)
			action(isSelected)
		end,
	})
end

local function addRowButton(view, group, text, action, tooltip)
	return view:AddSimpleButton(text, action, {
		inline = true,
		x = -(CONTROL_WIDTH + VIEW_PADDING),
		xAnchor = 1,
		offsetY = CONTROL_OFFSET_Y,
		width = CONTROL_WIDTH,
		tooltip = tooltip,
		rowBackgroundGroup = group,
	})
end

function SettingsUI.init()
	Event.SettingsLayerReady.Subscribe(SUBSCRIBER_ID, function(event)
		if SettingsUI.view then
			pcall(function()
				SettingsUI.view:Destroy()
			end)
		end

		local parent = event.component
		local view = prettyui.SimpleView.new(parent, {
			categoryID = "auto",
			width = parent.width,
			height = parent.height,
			rowBackgroundColours = ROW_BACKGROUND_COLOURS,
		})

		SettingsUI.view = view

		view:AddTitle({ text = "POF Trading Post Settings", rowBackground = false })

		-- Connection
		local statusText = addRow(view, "connection", "Connection", AuthHandler:getStatusText(), true)
		statusText.rgba = AuthHandler:getStatusColour()

		local function setStatus(text, colour)
			statusText.content = text or ""
			statusText.rgba = colour or AuthHandler:getStatusColour()
		end

		addRowButton(view, "connection", "Reconnect", function()
			setStatus("Reconnecting...")

			AuthHandler:reconnect(function(ok, problem)
				if ok then
					setStatus("Connected to the Trading Post.")
				else
					setStatus(problem)
				end
			end)
		end, "Try connecting to the Trading Post server again.")

		--Colour Blind
		addRow(
			view,
			"colourBlind",
			"Colour Blind Mode",
			"Switchs Red and Green to better colours",
			true
		)

		local colourBlindBox
		colourBlindBox = addRowCheckbox(view, "colourBlind", "Enabled", Settings.get("colourBlind"), function(selected)
			Settings.set("colourBlind", selected)

			colourBlindBox:SetSelected("Enabled", Settings.get("colourBlind"), false)
		end, "Turn on Colour blind mode")

		-- Secret key
		addRow(
			view,
			"secretKey",
			"Secret Key",
			"Log in with Discord at keensta-plugins.fyi/account to get your secret key, then enter it here. Use a different key for each RuneScape account. It's sent to the API to confirm your identity, do not share it with anyone else. Lost it? Regenerate it on the website, your listings are kept."
		)

		local keySection = view:AddCollapseButton("Show Secret Key", {
			expanded = false,
			rowBackgroundGroup = "secretKey",
		})

		local keyField = keySection:AddTextField({
			text = Settings.get("secretKey"),
			placeholder = "Enter your secret key here",
			maxLength = 40,
		})

		--Without this the buttons sat on top of each other..
		local keyButtonWidth = prettyui.SimpleButton.getSize("Generate New Key")

		keySection:AddSimpleButton("Set SecretKey", function()
			local newKey = keyField:GetText()

			if newKey == Settings.get("secretKey") and AuthHandler:isReady() then
				setStatus("That's already your key.")
				return
			end

			setStatus("Checking key...")

			AuthHandler:useKey(newKey, function(ok, problem)
				if ok then
					setStatus("Key accepted, connected to the Trading Post.")
				else
					setStatus(problem)
				end
			end)
		end, { width = keyButtonWidth })

		keySection:AddSimpleButton("Generate New Key", function()
			setStatus("Generating a new key...")

			AuthHandler:rotateKey(function(ok, result)
				if ok then
					keyField:SetText(result)
					setStatus("New key saved. Your old key no longer works.")
				else
					setStatus(result, AuthHandler.ERROR_COLOUR)
				end
			end)
		end, {
			inline = true,
			tooltip = "Makes a new key and stops the old one working. Use this if your key has been shared.",
			width = keyButtonWidth,
		})

		--Optional Method for non discord people if they didn't read welcome message parts
		view:AddText({
			text = "If you don't have a discord account you can reach out to IGN:Keensta for help this " ..
				"a case by case basis and I strongly recommend creating a discord acount first. "
		})

		--Steal the Error colour from auth handler as we already access it here for status.. :)
		view:AddTitle({ text = "Danger Zone", colour = AuthHandler.ERROR_COLOUR, rowBackground = false })

		-- Welcome screen
		addRow(
			view,
			"welcome",
			"Welcome Screen",
			"Show the welcome screen again the next time you open the Trading Post.",
			true
		)

		addRowButton(view, "welcome", "Reset", function()
			if Settings.set("seenWelcomeDialog", false) == false and Settings.get("seenWelcomeDialog") then
				setStatus(
					"Couldn't reset the welcome screen, try again once you've logged in.",
					AuthHandler.ERROR_COLOUR
				)
				return
			end

			setStatus("The welcome screen will show next time you open the Trading Post.")
		end, "Shows the welcome screen again next time.")

		-- Clear local data
		addRow(
			view,
			"clearData",
			"Clear Local Data",
			"Deletes your saved key and settings on this PC. Copy your key first, or regenerate it at keensta-plugins.fyi/account later.",
			true
		)

		addRowButton(view, "clearData", "Clear", function()
			prettyui.Confirm.new(parent, {
				categoryID = "auto",
				title = "CLEAR LOCAL DATA",
				height = 200,
				body = "This deletes your saved secret key from this PC. You will need a key to get back in, copy it first or regenerate it at keensta-plugins.fyi/account. This can't be undone.",
				confirmLabel = "Clear",
				confirmVariant = "negative",
				onConfirm = function()
					setStatus("Clearing local data...")
					keyField:SetText("")

					AuthHandler:clearLocalData(function(ok, problem)
						if ok then
							setStatus("Data cleared. Enter a secret key to connect again.")
						else
							setStatus(problem)
						end
					end)
				end,
			})
		end, "Deletes your saved key and settings on this PC.")

		view:RefreshRowBackgrounds()

		PofEvent.AuthChanged.Subscribe(SUBSCRIBER_ID, function(change)
			setStatus(change.text, AuthHandler:getStatusColour())

			if change.ready then
				keyField:SetText(Settings.get("secretKey"))
			end
		end)
	end)
end

function SettingsUI.shutdown()
	Event.SettingsLayerReady.Unsubscribe(SUBSCRIBER_ID)
	PofEvent.AuthChanged.Unsubscribe(SUBSCRIBER_ID)

	if SettingsUI.view then
		pcall(function()
			SettingsUI.view:Destroy()
		end)

		SettingsUI.view = nil
	end
end

return SettingsUI
