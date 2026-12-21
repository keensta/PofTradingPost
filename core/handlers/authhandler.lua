local PofEvent = require("core/util/pofevent")
local PlayerData = require("core/data/player")
local Settings = require("core/data/settings")
local API = require("core/data/api")

--[[

    AuthHandler:
    Gets the player connected to the API.

    Once PlayerData knows who you are (PlayerReady Event fired in player.lua):
    - No saved secret key - nothing is sent. The player gets a key from keensta-plugins.fyi/account (Discord login)
      and enters it in Settings. One key per RuneScape account, up to 3 per Discord account.

      The tracking ID is NEVER sent to the server, it's only used locally to keep each account's settings apart
      (core/data/settings.lua). So the secret key is the only thing that ties you to your listings. If it's lost
      the player can regenerate it on the website and keep their listings.

      Might add a potental admin plugin to use personally to help recover listings or remove listings that a lost player owned
      though this might be useless if we just make the Database clear old listings after a set time? We shall see. 

      Player table is checked by a automatic routiune every couple of days and existing players not seen for over 4 months are wiped. 

    - Saved key - POST /auth/session to check it and keep the display name updated.

    Fires PofEvent.AuthChanged({ ready, status, text }) whenever the state changes.

    Other handlers API calls only work once ready.
]]

local AuthHandler = {
	status = "waiting",
	message = nil,
	connecting = false,
}

AuthHandler.Status = {
	WAITING = "waiting",
	CONNECTING = "connecting",
	CONNECTED = "connected",
	NO_KEY = "noKey",
	BAD_KEY = "badKey",
	OFFLINE = "offline",
	NO_PERMISSION = "noPermission",
}

local STATUS_TEXT = {
	waiting = "Waiting for your player details...",
	connecting = "Connecting to the Trading Post...",
	connected = "Connected to the Trading Post.",
	noKey = "Get your secret key at keensta-plugins.fyi/account, then enter it in Settings.",
	badKey = "Your secret key wasn't accepted. Enter the right one in Settings, or make a new one at keensta-plugins.fyi/account.",
	offline = "Can't reach the Trading Post server, will try again shortly.",
	noPermission = "POF Trading Post needs the tracking and HTTP permissions enabled.",
}

local STATUS_COLOURS = {
	connected = 0x5FD35FFF, -- green
	noKey = 0xFFA040FF, -- orange
	badKey = 0xFFA040FF, -- orange
	waiting = 0x5AA9FFFF, -- blue
	connecting = 0x5AA9FFFF, -- blue
}

AuthHandler.ERROR_COLOUR = 0xE05050FF -- red

local SUBSCRIBER_ID = "pofTradingPost_authHandler"

local function setStatus(status, message)
	AuthHandler.status = status
	AuthHandler.message = message

	PofEvent.AuthChanged.Fire({
		ready = status == AuthHandler.Status.CONNECTED,
		status = status,
		text = AuthHandler:getStatusText(),
	})
end

function AuthHandler:canReconnect()
	return self.status ~= self.Status.CONNECTED and not self.connecting
end

function AuthHandler:init()
	PofEvent.PlayerReady.Subscribe(SUBSCRIBER_ID, function()
		self:connect()
	end)

	if not Plugin.HasPermission(PluginPermissions.trackingAccess) then
		setStatus(self.Status.NO_PERMISSION)
	end
end

function AuthHandler:isReady()
	return self.status == self.Status.CONNECTED
end

function AuthHandler:getStatus()
	return self.status
end

function AuthHandler:getStatusText()
	return self.message or STATUS_TEXT[self.status] or ""
end

function AuthHandler:getStatusColour(status)
	return STATUS_COLOURS[status or self.status] or self.ERROR_COLOUR
end

function AuthHandler:connect(onDone)
	onDone = onDone or function() end

	if self.connecting then
		onDone(false, "Already connecting.")
		return
	end

	if not PlayerData.isReady() then
		setStatus(self.Status.WAITING)
		onDone(false, STATUS_TEXT.waiting)
		return
	end

	if not Plugin.HasPermission(PluginPermissions.httpAccess) then
		setStatus(self.Status.NO_PERMISSION)
		onDone(false, STATUS_TEXT.noPermission)
		return
	end

	local key = Settings.get("secretKey")

	if key == nil or key == "" then
		setStatus(self.Status.NO_KEY)
		onDone(false, STATUS_TEXT.noKey)
		return
	end

	self.connecting = true
	setStatus(self.Status.CONNECTING)
	self:startSession(onDone)
end

function AuthHandler:startSession(onDone)
	API.session(PlayerData.getName(), function(ok, data, code)
		if ok then
			self.connecting = false
			Settings.set("keyRegistered", true)
			setStatus(self.Status.CONNECTED)
			onDone(true)
		elseif code == 401 then
			-- Wrong key, or it was regenerated on the website. The player enters the right one in Settings.
			self.connecting = false
			setStatus(self.Status.BAD_KEY)
			onDone(false, STATUS_TEXT.badKey)
		else
			self.connecting = false
			setStatus(self.Status.OFFLINE, data)
			onDone(false, data)
		end
	end)
end

-- Settings page "Set SecretKey" save the key the player typed in and try it.
function AuthHandler:useKey(key, onDone)
	onDone = onDone or function() end
	key = key and key:gsub("^%s+", ""):gsub("%s+$", "") or ""

	if key == "" then
		onDone(false, "Enter your secret key first.")
		return
	end

	local currentKey = Settings.get("secretKey")

	if currentKey ~= "" and currentKey ~= key then
		Settings.set("previousSecretKey", currentKey)
	end

	if not Settings.set("secretKey", key) and Settings.get("secretKey") ~= key then
		onDone(false, "Couldn't save the key, try again once you're logged in.")
		return
	end

	self:connect(onDone)
end

-- Settings page "New Key" server makes a new key, the old one stops working.
function AuthHandler:rotateKey(onDone)
	onDone = onDone or function() end

	if not self:isReady() then
		onDone(false, "Connect to the Trading Post first.")
		return
	end

	API.rotateKey(function(ok, data)
		if not ok then
			onDone(false, data)
			return
		end

		Settings.set("previousSecretKey", Settings.get("secretKey"))
		Settings.set("secretKey", data.secretKey)

		onDone(true, data.secretKey)
	end)
end

function AuthHandler:clearLocalData(onDone)
	onDone = onDone or function() end

	if self.connecting then
		onDone(false, "Still connecting, try again in a moment.")
		return
	end

	if not Settings.clearAll() then
		onDone(false, "Couldn't clear your data, try again once you're logged in.")
		return
	end

	setStatus(self.Status.NO_KEY)
	onDone(true)
end

function AuthHandler:reconnect(onDone)
	onDone = onDone or function() end

	if self.connecting then
		onDone(false, "Already connecting, give it a moment.")
		return
	end

	self:connect(onDone)
end

function AuthHandler:shutdown()
	PofEvent.PlayerReady.Unsubscribe(SUBSCRIBER_ID)
end

return AuthHandler
