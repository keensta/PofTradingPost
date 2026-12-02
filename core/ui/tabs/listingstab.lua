local PofEvent = require("core/util/pofevent")
local OffersHandler = require("core/handlers/offershandler")
local ListingsHandler = require("core/handlers/listingshandler")
local AuthHandler = require("core/handlers/authhandler")
local OfferDialog = require("core/ui/dialogs/offerdialog")
local Animal = require("core/models/animal")

--[[
    Everyone's active listings, one animal type (variant) at a time.

    Filter bar at the top: Type combo box (from GET /listings/variants, types that have listings, with counts),
    Sort By combo box and an Apply button. Changing the combo boxes does nothing on its own, the table
    only gets new rows when Apply is pressed (GET /listings?variant=X, 2000 at a time, Load More gets the next 2000
    subjest to change need to run tests on load times for higher listing loads to maybe just get rid of loadmore button).

    Players make offers from here. Your own listings show as "Yours" and listings you've
    already got a pending offer on show as "Offered".
]]

local ListingsTab = {}
ListingsTab.__index = ListingsTab

local FILTER_HEIGHT = 40
local GAP = 6
local CONTROL_HEIGHT = 28
local TYPE_WIDTH = 260
local SORT_WIDTH = 200
local APPLY_WIDTH = 90
local LOAD_MORE_WIDTH = 110
local MESSAGE_COLOUR = 0xC9BEA4FF
local SUBSCRIBER_ID = "pofTradingPost_listingsTab"

local SORTS = {
    { id = 1, label = "Newest" },
    { id = 2, label = "Price: Low to High" },
    { id = 3, label = "Price: High to Low" },
    { id = 4, label = "Quantity: High to Low" },
}

local SORT_FUNCTIONS = {
    [2] = function(a, b) return a:getPrice() < b:getPrice() end,
    [3] = function(a, b) return a:getPrice() > b:getPrice() end,
    [4] = function(a, b) return a:getQuantity() > b:getQuantity() end,
}

local AGE_RANK = {}
for rank, age in ipairs(Animal.getAges()) do
    AGE_RANK[age] = rank
end

local function traitSortValue(slot)
    return function(row)
        return row.animal.traits[slot]
    end
end

-- Last applied filter, kept between tab switches since the tab is rebuilt every time
local lastApplied = { type = nil, sort = 1 }

function ListingsTab.new(pageLayer, options)
    options = options or {}

    local self = setmetatable({}, ListingsTab)
    self.pageLayer = pageLayer

    self.width = options.width
    self.height = options.height
    self.dialogParent = options.dialogParent

    -- What the table is showing (only changes on Apply)
    self.appliedType = lastApplied.type
    self.appliedSort = lastApplied.sort
    self.shownListings = {}

    self.typeByID = {}
    self.offerDialog = nil

    self:buildFilterBar()
    self:buildGrid()

    -- Subscribe before loading, cached data fires its event straight away
    PofEvent.ListingsUpdated.Subscribe(SUBSCRIBER_ID, function(event)
        if event.type == "variants" then
            self:updateTypeCombo()
        elseif event.type == "variantLoaded" and event.variant == self.appliedType then
            self:showApplied()
        end

        self:updateLoadMore()
    end)

    -- Offer button state depends on offers too, same rows just redrawn
    PofEvent.OffersUpdated.Subscribe(SUBSCRIBER_ID, function(event)
        if event.type == "nameLoaded" or event.type == "busy" then return end

        if event.type == "created" or event.type == "withdrawn" then
            self.grid:Refresh()
            return
        end

        self:refreshGrid(true)
    end)

    -- Connected after the tab opened (first start / server came back)
    PofEvent.AuthChanged.Subscribe(SUBSCRIBER_ID, function(change)
        if change.ready then
            self:loadVariants()

            if self.appliedType ~= nil then self:loadApplied() end
        else
            self:setMessage(change.text)
        end
    end)

    self:loadVariants()

    -- Put back what was showing before the tab switch (loadVariant uses its cache if it's fresh)
    if self.appliedType ~= nil then
        self:loadApplied()
    end

    return self
end

function ListingsTab:setMessage(text)
    if self.messageText ~= nil then
        self.messageText.content = text or ""
    end
end

-- GET /listings/variants, the event then fills the Type combo box.
function ListingsTab:loadVariants()
    if not AuthHandler:isReady() then
        self:setMessage(AuthHandler:getStatusText())
        return
    end

    ListingsHandler:loadVariants(function(ok, problem)
        if not ok then self:setMessage(problem) end
    end)
end

function ListingsTab:buildFilterBar()
    local y = math.floor((FILTER_HEIGHT - CONTROL_HEIGHT) / 2)
    local x = 0

    self.typeCombo = prettyui.ComboBox.new(self.pageLayer, {
        x = x, y = y, width = TYPE_WIDTH, height = CONTROL_HEIGHT,
        entries = {},
        tooltip = "Animal type to show.",
    })
    x = x + TYPE_WIDTH + GAP

    self.sortCombo = prettyui.ComboBox.new(self.pageLayer, {
        x = x, y = y, width = SORT_WIDTH, height = CONTROL_HEIGHT,
        entries = SORTS,
        selectedID = self.appliedSort,
        tooltip = "Sort the listings by.",
    })
    x = x + SORT_WIDTH + GAP

    prettyui.SimpleButton.new(self.pageLayer, "Apply", function()
        self:apply()
    end, {
        x = x, y = y, width = APPLY_WIDTH, height = CONTROL_HEIGHT,
        tooltip = "Show listings for the selected type.",
    })
    x = x + APPLY_WIDTH + GAP

    self.loadMoreButton = prettyui.SimpleButton.new(self.pageLayer, "Load More", function()
        if self.appliedType == nil then return end

        self:setMessage("Loading more...")

        ListingsHandler:loadMore(self.appliedType, function(ok, problem)
            self:setMessage(ok and "" or problem)
        end)
    end, {
        x = x, y = y, width = LOAD_MORE_WIDTH, height = CONTROL_HEIGHT,
        disabled = true,
        tooltip = "Load the next 2000 listings of this type.",
    })
    x = x + LOAD_MORE_WIDTH + GAP * 2

    self.messageText = prettyui.Text.new(self.pageLayer, {
        text = "",
        x = x,
        y = y,
        width = self.width - x,
        height = CONTROL_HEIGHT,
        colour = MESSAGE_COLOUR,
    })
end

-- Fills the Type combo box, keeping whatever the player had picked if it's still there.
function ListingsTab:updateTypeCombo()
    local variants = ListingsHandler:getVariants()
    local pickedType = self:getPickedType() or self.appliedType
    local selectedID = nil

    self.typeByID = {}

    local entries = {}

    for i, entry in ipairs(variants) do
        self.typeByID[i] = entry.variant
        entries[i] = { label = formatStr("{} ({})", entry.variant, entry.count), id = i }

        if entry.variant == pickedType then selectedID = i end
    end

    -- No "All Animals" on purpose, default to the first type
    if selectedID == nil and #entries > 0 then selectedID = 1 end

    self.typeCombo:SetEntries(entries, selectedID)

    if #entries == 0 then
        self:setMessage("No listings yet.")
    elseif self.appliedType == nil then
        self:setMessage("Pick a type and press Apply.")
    end
end

function ListingsTab:getPickedType()
    local entryID = self.typeCombo and self.typeCombo:GetSelectedID()

    return entryID and self.typeByID[entryID] or nil
end

-- Apply pressed, the only thing that changes which listings the table shows.
function ListingsTab:apply()
    local pickedType = self:getPickedType()

    if pickedType == nil then
        self:setMessage("Pick a type first.")
        return
    end

     if self.appliedType ~= nil and self.appliedType ~= pickedType then
        ListingsHandler:dropVariant(self.appliedType, OffersHandler:getListingIds())

        self.shownListings = {}
        self:refreshGrid()
    end

    self.appliedType = pickedType
    self.appliedSort = self.sortCombo:GetSelectedID() or 1

    lastApplied.type = self.appliedType
    lastApplied.sort = self.appliedSort

    self:loadApplied()
end

-- GET /listings?variant=X (first page). The "variantLoaded" event fills the table.
function ListingsTab:loadApplied()
    if not AuthHandler:isReady() then
        self:setMessage(AuthHandler:getStatusText())
        return
    end

    self:setMessage("Loading " .. self.appliedType .. "...")

    ListingsHandler:loadVariant(self.appliedType, function(ok, problem)
        self:setMessage(ok and "" or problem)
    end)
end

--[[ Refresh button (TradingPostUI). Same as Apply on what's already showing, but skips the cache.
function ListingsTab:refresh()
    self:loadVariants()

    if self.appliedType == nil or not AuthHandler:isReady() then return end

    self:setMessage("Loading " .. self.appliedType .. "...")

    ListingsHandler:loadVariant(self.appliedType, function(ok, problem)
        self:setMessage(ok and "" or problem)
    end, true)
end
]]

-- Takes the applied type's listings, sorts them and puts them in the table.
function ListingsTab:showApplied()
    local listings = ListingsHandler:getVariantListings(self.appliedType)
    local sortFunction = SORT_FUNCTIONS[self.appliedSort]

    if sortFunction ~= nil then
        table.sort(listings, sortFunction)
    end

    self.shownListings = listings
    self:refreshGrid()
end

function ListingsTab:openOfferDialog(listing)
    if self.offerDialog ~= nil and self.offerDialog:isOpen() then
        self.offerDialog:destroy()
    end

    self.offerDialog = OfferDialog.new(self.dialogParent, { listing = listing })
end

local function offerButtonState(listing)
    if ListingsHandler:isPlayerListing(listing) then
        return "Yours", true, "This is your listing."
    end

    if OffersHandler:getPlayerOfferFor(listing.id) ~= nil then
        return "Offered", true, "You already have a pending offer on this listing."
    end

    return "Offer", false, nil
end

function ListingsTab:buildGrid()
    local gridY = FILTER_HEIGHT + GAP

    self.grid = prettyui.Table.new(self.pageLayer, {
        x = 0,
        y = gridY,
        width = self.width,
        height = self.height - gridY,
        rowHeight = 60,
        stretch = true,
        emptyText = "No listings to show. Pick a type and press Apply.",
        columns = {
            { label = "", width = 70, keepFirst = true,
                render = function(cell, row, cellWidth, cellHeight)
                    local icon = row.icon

                    if icon == nil then return end

                    if icon.item ~= nil then
                        local sprite = prettyui.Sprite.new(cell, -1, {
                            x = math.floor((cellWidth - 36) / 2),
                            y = math.floor((cellHeight - 32) / 2),
                            width = 36,
                            height = 32,
                            tooltip = row.type,
                        })

                        sprite.root:SetAssociatedObject(icon.item)

                        return sprite
                    end

                    if icon.sprite ~= nil then
                        return prettyui.Sprite.new(cell, id.Sprite[icon.sprite], {
                            x = math.floor((cellWidth - 36) / 2),
                            y = math.floor((cellHeight - 32) / 2),
                            width = 36,
                            height = 32,
                            tooltip = row.type,
                        })
                    end
                end
            },
            { key = "type", label = "Type", width = 200 },
            { key = "quantity", label = "Quantity", width = 70, sortable = true, draggable = true },
            { key = "price", label = "Price (each)", width = 90, sortable = true, draggable = true,
                sortValue = function(row) return row.animal.price end },
            { key = "age", label = "Age", width = 90, sortable = true,
                sortValue = function(row) return AGE_RANK[row.age] end },
            { key = "trait1", label = "Trait 1", width = 160, sortable = true, draggable = true,
                sortValue = traitSortValue(1) },
            { key = "trait2", label = "Trait 2", width = 160, sortable = true, draggable = true,
                sortValue = traitSortValue(2) },
            { key = "trait3", label = "Trait 3", width = 160, sortable = true, draggable = true,
                sortValue = traitSortValue(3) },
            {
                label = "Offer",
                width = 90,
                stretch = false,
                render = function(cell, row, cellWidth, cellHeight)
                    local text, disabled, tooltip = offerButtonState(row.listing)

                    return prettyui.SimpleButton.new(cell, text, function()
                        self:openOfferDialog(row.listing)
                    end, {
                        x = 6, y = 10, width = cellWidth - 12, height = cellHeight - 20,
                        disabled = disabled,
                        tooltip = tooltip,
                    })
                end
            }
        }
    })
end

function ListingsTab:updateLoadMore()
    if self.loadMoreButton == nil then return end

    local canLoadMore = self.appliedType ~= nil and ListingsHandler:hasMore(self.appliedType)
        and not ListingsHandler:isLoading(self.appliedType)

    self.loadMoreButton:SetDisabled(not canLoadMore)
end

-- Redraws the rows we're already showing (sold out / cancelled ones drop off), never adds new ones.
function ListingsTab:refreshGrid(keepScroll)
    local rows = {}

    for _, listing in ipairs(self.shownListings) do
        if listing:isActive() and ListingsHandler:getListingById(listing.id) ~= nil then
            rows[#rows + 1] = listing:toRow()
        end
    end

    self.grid:SetRows(rows, keepScroll == true)
end

function ListingsTab:destroy()
    PofEvent.ListingsUpdated.Unsubscribe(SUBSCRIBER_ID)
    PofEvent.OffersUpdated.Unsubscribe(SUBSCRIBER_ID)
    PofEvent.AuthChanged.Unsubscribe(SUBSCRIBER_ID)

    if self.offerDialog ~= nil then
        self.offerDialog:destroy()
        self.offerDialog = nil
    end

    if self.typeCombo ~= nil then
        pcall(function() self.typeCombo:Destroy() end)
        self.typeCombo = nil
    end

    if self.sortCombo ~= nil then
        pcall(function() self.sortCombo:Destroy() end)
        self.sortCombo = nil
    end
end

return ListingsTab