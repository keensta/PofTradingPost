local PofEvent = require("core/util/pofevent")
local OffersHandler = require("core/handlers/offershandler")
local ListingsHandler = require("core/handlers/listingshandler")
local AuthHandler = require("core/handlers/authhandler")
local OfferDialog = require("core/ui/dialogs/offerdialog")
local Animal = require("core/models/animal")
local AnimalSpecies = require("core/models/animalspecies")
local AnimalTraits = require("core/models/animaltraits")
local Badges = require("core/ui/components/badges")

--[[
    Everyone's active listings, one animal type (variant) at a time.

    Filter bar at the top: Type combo box (from GET /listings/variants, types that have listings, with counts),
    Age and Trait filter combo boxes, Sort By combo box and an Apply button.
    Age and Trait are client side filters on the listings already loaded for the type, no extra requests.
    Changing the combo boxes does nothing on its own, the table only gets new rows when Apply is pressed (GET /listings?variant=X, 2000 at a time, Load More gets the next 2000
    subjest to change need to run tests on load times for higher listing loads to maybe just get rid of loadmore button).

    Players make offers from here. Your own listings show as "Yours" and listings you've
    already got a pending offer on show as "Offered".
]]

local ListingsTab = {}
ListingsTab.__index = ListingsTab

local FILTER_HEIGHT = 40
local GAP = 6
local CONTROL_HEIGHT = 28
local TYPE_WIDTH = 220
local AGE_WIDTH = 120
local TRAIT_WIDTH = 150
local SORT_WIDTH = 170
local APPLY_WIDTH = 70
local LOAD_MORE_WIDTH = 100
local ANY_ID = 1
local MESSAGE_COLOUR = 0xC9BEA4FF
local SUBSCRIBER_ID = "pofTradingPost_listingsTab"

-- Last applied filter, kept between tab switches since the tab is rebuilt every time
local lastApplied = { type = nil, sort = 1, age = nil, trait = nil }

local SORTS = {
	{ id = 1, label = "Newest" },
	{ id = 2, label = "Price: Low to High" },
	{ id = 3, label = "Price: High to Low" },
	{ id = 4, label = "Quantity: High to Low" },
}

local SORT_FUNCTIONS = {
	[2] = function(a, b)
		return a:getPrice() < b:getPrice()
	end,
	[3] = function(a, b)
		return a:getPrice() > b:getPrice()
	end,
	[4] = function(a, b)
		return a:getQuantity() > b:getQuantity()
	end,
}

local AGE_ENTRIES = { { label = "Any Age", id = ANY_ID, order = 0 } }
local AGE_BY_ID = {}

for i, age in ipairs(Animal.getAges()) do
	AGE_ENTRIES[#AGE_ENTRIES + 1] = { label = age, id = i + 1, order = i }
	AGE_BY_ID[i + 1] = age
end

local function ageToID(age)
	for entryID, name in pairs(AGE_BY_ID) do
		if name == age then
			return entryID
		end
	end

	return ANY_ID
end

local function speciesForVariant(variant)
	for _, speciesName in ipairs(AnimalSpecies.getSpeciesNames()) do
		for _, variantName in ipairs(AnimalSpecies.getVariants(speciesName)) do
			if variantName == variant then
				return speciesName
			end
		end
	end

	return nil
end

-- Every trait the variant's species can have in any slot, alphabetical, no duplicates.
local function traitsForVariant(variant)
	local speciesName = speciesForVariant(variant)
	local seen, out = {}, {}

	if speciesName == nil then
		return out
	end

	for slot = 1, 3 do
		for _, traitName in ipairs(AnimalTraits.getOptions(speciesName, slot)) do
			if not seen[traitName] then
				seen[traitName] = true
				out[#out + 1] = traitName
			end
		end
	end

	table.sort(out)

	return out
end

local function traitSortValue(row)
	local list = {}

	for slot = 1, 3 do
		if row.animal.traits[slot] ~= nil then
			list[#list + 1] = row.animal.traits[slot]
		end
	end

	return table.concat(list, " ")
end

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
	self.appliedAge = lastApplied.age
	self.appliedTrait = lastApplied.trait
	self.shownListings = {}

	self.typeByID = {}
	self.traitByID = {}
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
		if event.type == "nameLoaded" or event.type == "busy" then
			return
		end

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

			if self.appliedType ~= nil then
				self:loadApplied()
			end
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
		if not ok then
			self:setMessage(problem)
		end
	end)
end

function ListingsTab:buildFilterBar()
	local y = math.floor((FILTER_HEIGHT - CONTROL_HEIGHT) / 2)
	local x = 0

	self.typeCombo = prettyui.ComboBox.new(self.pageLayer, {
		x = x,
		y = y,
		width = TYPE_WIDTH,
		height = CONTROL_HEIGHT,
		entries = {},
		tooltip = "Animal type to show.",
		onChange = function()
			self:updateTraitCombo(self:getPickedType())
		end,
	})
	x = x + TYPE_WIDTH + GAP

	self.ageCombo = prettyui.ComboBox.new(self.pageLayer, {
		x = x,
		y = y,
		width = AGE_WIDTH,
		height = CONTROL_HEIGHT,
		entries = AGE_ENTRIES,
		selectedID = ageToID(self.appliedAge),
		tooltip = "Only show this age.",
	})
	x = x + AGE_WIDTH + GAP

	self.traitCombo = prettyui.ComboBox.new(self.pageLayer, {
		x = x,
		y = y,
		width = TRAIT_WIDTH,
		height = CONTROL_HEIGHT,
		entries = { { label = "Any Trait", id = ANY_ID } },
		selectedID = ANY_ID,
		tooltip = "Only show animals with this trait in any slot.",
	})
	x = x + TRAIT_WIDTH + GAP

	self.sortCombo = prettyui.ComboBox.new(self.pageLayer, {
		x = x,
		y = y,
		width = SORT_WIDTH,
		height = CONTROL_HEIGHT,
		entries = SORTS,
		selectedID = self.appliedSort,
		tooltip = "Sort the listings by.",
	})
	x = x + SORT_WIDTH + GAP

	prettyui.SimpleButton.new(self.pageLayer, "Apply", function()
		self:apply()
	end, {
		x = x,
		y = y,
		width = APPLY_WIDTH,
		height = CONTROL_HEIGHT,
		tooltip = "Show listings for the selected type.",
	})
	x = x + APPLY_WIDTH + GAP

	self.loadMoreButton = prettyui.SimpleButton.new(self.pageLayer, "Load More", function()
		if self.appliedType == nil then
			return
		end

		self:setMessage("Loading more...")

		ListingsHandler:loadMore(self.appliedType, function(ok, problem)
			self:setMessage(ok and "" or problem)
		end)
	end, {
		x = x,
		y = y,
		width = LOAD_MORE_WIDTH,
		height = CONTROL_HEIGHT,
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

		if entry.variant == pickedType then
			selectedID = i
		end
	end

	-- No "All Animals" on purpose, default to the first type
	if selectedID == nil and #entries > 0 then
		selectedID = 1
	end

	self.typeCombo:SetEntries(entries, selectedID)
	self:updateTraitCombo(self:getPickedType())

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

function ListingsTab:getPickedAge()
	local entryID = self.ageCombo and self.ageCombo:GetSelectedID()

	return entryID and AGE_BY_ID[entryID] or nil
end

function ListingsTab:getPickedTrait()
	local entryID = self.traitCombo and self.traitCombo:GetSelectedID()

	return entryID and self.traitByID[entryID] or nil
end

-- Trait choices follow the picked type's species, keeps the picked trait if the new species can have it.
function ListingsTab:updateTraitCombo(variant)
	if self.traitCombo == nil then
		return
	end

	local keepTrait = self:getPickedTrait() or self.appliedTrait
	local entries = { { label = "Any Trait", id = ANY_ID } }
	local selectedID = ANY_ID

	self.traitByID = {}

	for i, traitName in ipairs(variant and traitsForVariant(variant) or {}) do
		local entryID = i + 1

		self.traitByID[entryID] = traitName
		entries[#entries + 1] = { label = traitName, id = entryID }

		if traitName == keepTrait then
			selectedID = entryID
		end
	end

	self.traitCombo:SetEntries(entries, selectedID)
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
	self.appliedAge = self:getPickedAge()
	self.appliedTrait = self:getPickedTrait()

	lastApplied.type = self.appliedType
	lastApplied.sort = self.appliedSort
	lastApplied.age = self.appliedAge
	lastApplied.trait = self.appliedTrait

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

--[[ 
	Refresh button (TradingPostUI). Same as Apply on what's already showing, but skips the cache.
]]
function ListingsTab:refresh()
    self:loadVariants()

    if self.appliedType == nil or not AuthHandler:isReady() then return end

    self:setMessage("Loading " .. self.appliedType .. "...")

    ListingsHandler:loadVariant(self.appliedType, function(ok, problem)
        self:setMessage(ok and "" or problem)
    end, true)
end


-- Takes the applied type's listings, filters by age / trait, sorts them and puts them in the table.
function ListingsTab:showApplied()
	local listings = {}

	for _, listing in ipairs(ListingsHandler:getVariantListings(self.appliedType)) do
		local animal = listing.animal
		local ageOk = self.appliedAge == nil or animal.age == self.appliedAge
		local traitOk = self.appliedTrait == nil or animal:hasTrait(self.appliedTrait)

		if ageOk and traitOk then
			listings[#listings + 1] = listing
		end
	end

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
		rowHeight = 80,
		stretch = true,
		emptyText = "No listings to show. Pick a type and press Apply.",
		columns = {
			{
				label = "",
				width = 80,
				keepFirst = true,
				render = function(cell, row, cellWidth, cellHeight)
					local icon = row.icon

					if icon == nil then
						return
					end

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
				end,
			},
			{ key = "type", label = "Type", width = 200 },
			{ key = "quantity", label = "Quantity", width = 70, sortable = true, draggable = true },
			{
				key = "price",
				label = "Price (each)",
				width = 90,
				sortable = true,
				draggable = true,
				sortValue = function(row)
					return row.animal.price
				end,
			},
			{
				key = "age",
				label = "Age",
				width = 90,
				sortable = true,
				draggable = true,
				sortValue = function(row)
					return Animal.getAgeRank(row.age)
				end,
			},
			{
				key = "traits",
				label = "Traits",
				width = 100,
				sortable = true,
				draggable = true,
				sortValue = traitSortValue,
				render = function(cell, row, cellWidth, cellHeight)
					Badges.render(
						cell,
						row.animal:getTraitList(),
						cellWidth,
						cellHeight,
						{ emptyText = "No Traits", style = "positiveTrait", direction = "vertical" }
					)
				end,
			},
			{
				label = "Offer",
				width = 90,
				stretch = false,
				render = function(cell, row, cellWidth, cellHeight)
					local text, disabled, tooltip = offerButtonState(row.listing)
					local buttonWidth = cellWidth - 12
					local buttonHeight = 30

					return prettyui.SimpleButton.new(cell, text, function()
						self:openOfferDialog(row.listing)
					end, {
						x = math.floor((cellWidth - buttonWidth) / 2),
						y = math.floor((cellHeight - buttonHeight) / 2),
						width = buttonWidth,
						height = buttonHeight,
						disabled = disabled,
						tooltip = tooltip,
					})
				end,
			},
		},
	})
end

function ListingsTab:updateLoadMore()
	if self.loadMoreButton == nil then
		return
	end

	local canLoadMore = self.appliedType ~= nil
		and ListingsHandler:hasMore(self.appliedType)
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
		pcall(function()
			self.typeCombo:Destroy()
		end)
		self.typeCombo = nil
	end

	for _, key in ipairs({ "ageCombo", "traitCombo", "sortCombo" }) do
		if self[key] ~= nil then
			pcall(function()
				self[key]:Destroy()
			end)
			self[key] = nil
		end
	end
end

return ListingsTab
