local PofEvent = require("core/util/pofevent")
local AuthHandler = require("core/handlers/authhandler")
local ListingsHandler = require("core/handlers/listingshandler")
local OffersHandler = require("core/handlers/offershandler")

--[[
    
    Keeps offers up to date while the Trading Post window is open.

    - Window opens (TradingPostUI calls Sync.start) - refresh straight away.
    - Every REFRESH_MINUTES while it's open - refresh again, so buyers see accepted offers appear
      on their Trades tab without reopening the window.

    If we're not connected to the API yet (server was down), each refresh retries the connection instead.

    Refresh button (TradingPostUI) - calls Sync.buttonRefresh, only allowed once every BUTTON_REFRESH minutes.
    buttonTick has its own counter so it isn't wiped when ticks resets on a normal refresh.

    Countdown (TradingPostUI) - Sync.getMinutesLeft gives whole minutes until the next refresh (rounded up),
    onCountdownChanged is called whenever that number changes so the label isn't updated every tick.

    If the player has no listings and no offers (so no trades either) we skip GET /offers, there's nothing for them.

    Uses the ServerLogic tick (every 0.6 seconds) to count time, the client API has no timers.
]]

local REFRESH_MINUTES = 3
local BUTTON_REFRESH = 2

local SECONDS_PER_TICK = 0.6
local REFRESH_TICKS = math.floor(REFRESH_MINUTES * 60 / SECONDS_PER_TICK)
local BUTTON_REFRESH_TICKS = math.ceil(BUTTON_REFRESH * 60 / SECONDS_PER_TICK)

local Sync = {
    running = false,
    ticks = 0,
    buttonTick = BUTTON_REFRESH_TICKS, 
    onButtonReady = nil, -- set by TradingPostUI to re-enable the Refresh button
    onCountdownChanged = nil, -- set by TradingPostUI to update the "Next sync" label
    lastMinutesLeft = nil,
}

local SUBSCRIBER_ID = "pofTradingPost_sync"

function Sync.init()
    Event.ServerLogic.Subscribe(SUBSCRIBER_ID, function()
        ListingsHandler:onTick()
        Sync.onTick()
    end)

    -- Connected while the window was open (e.g. first ever start), fetch now
    PofEvent.AuthChanged.Subscribe(SUBSCRIBER_ID, function(change)
        if change.ready then
            -- Could be a different key, don't trust "has nothing" from the old one
            OffersHandler.loaded = false

            if Sync.running then Sync.refreshNow() end
        end
    end)
end

function Sync.onTick()
    if not Sync.running then return end

    Sync.ticks = Sync.ticks + 1

    if Sync.buttonTick < BUTTON_REFRESH_TICKS then
        Sync.buttonTick = Sync.buttonTick + 1

        if Sync.buttonTick >= BUTTON_REFRESH_TICKS and Sync.onButtonReady ~= nil then
            Sync.onButtonReady()
        end
    end

    if Sync.ticks >= REFRESH_TICKS then
        Sync.refreshNow()
    end

    local minutesLeft = Sync.getMinutesLeft()

    if minutesLeft ~= Sync.lastMinutesLeft then
        Sync.lastMinutesLeft = minutesLeft

        if Sync.onCountdownChanged ~= nil then
            Sync.onCountdownChanged(minutesLeft)
        end
    end
end

-- Whole minutes until the next refresh, rounded up so the last minute shows 1 not 0
function Sync.getMinutesLeft()
    local secondsLeft = (REFRESH_TICKS - Sync.ticks) * SECONDS_PER_TICK

    return math.max(1, math.ceil(secondsLeft / 60))
end

function Sync.canButtonRefresh()
    return Sync.buttonTick >= BUTTON_REFRESH_TICKS
end

function Sync.buttonRefresh()
    if not Sync.canButtonRefresh() then return false end

    Sync.buttonTick = 0
    Sync.refreshNow(true)

    return true
end

function Sync.refreshNow(buttonRefresh)
    
    if buttonRefresh ~= true then
        Sync.ticks = 0
    end
    
    if not AuthHandler:isReady() then
        -- Only retry when the server was unreachable. Missing / bad keys need the player to act in Settings.
        if AuthHandler:getStatus() == AuthHandler.Status.OFFLINE then
            AuthHandler:connect()
        end
        return
    end

    -- /listings/mine is only fetched once per connection, after that this is instant
    ListingsHandler:loadMyListings(function(ok)
        local hasNothing = ok and OffersHandler.loaded and #OffersHandler.offers == 0
            and #ListingsHandler:getPlayerListings() == 0

        if hasNothing then return end

        OffersHandler:refresh()
    end)
end

-- Window opened
function Sync.start()
    Sync.running = true
    Sync.refreshNow()
end

-- Window closed
function Sync.stop()
    Sync.running = false
    Sync.ticks = 0
    Sync.lastMinutesLeft = nil
end

function Sync.shutdown()
    Sync.stop()
    Event.ServerLogic.Unsubscribe(SUBSCRIBER_ID)
    PofEvent.AuthChanged.Unsubscribe(SUBSCRIBER_ID)
end

return Sync