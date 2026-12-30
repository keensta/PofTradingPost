local AnimalTraits = require("core/models/animaltraits")
local Settings = require("core/data/settings")

local Badges = {}

--[[
    Badges as found in many UIs now in runescape!

    prettyui doesn't have a badges component so these are built from prettyui.NewComponent so they get
    prettyuis component ID handling

	Docs for if anyone wishes to take these and use for there own project you can copy and drop this file 
	into your plugin. and use the below method to get badges. By only changing some minimal stuff. 

    Badges.render(cell, labels, cellWidth, cellHeight, options)
        labels    - list of strings
        options
            style     - STYLES key used for every badge (default "positiveTrait")
            styleFor  - optional function(label) -> STYLES key, wins over style
            emptyText - shown as plain muted text when there are no labels (default "")
            align     - "left" (default) or "right"

    Returns nothing, everything is a child of the cell so the Table destroys it with the row.
]]

local FONT = id.Font.MUSEO_SANS_13PT_REGULAR
local BADGE_HEIGHT = 20
local BADGE_PADDING = 7
local BADGE_GAP = 4
local CELL_INSET = 8

local VERTICAL_WIDTH = 130
local VERTICAL_HEIGHT = 18
local VERTICAL_GAP = 4
local MAX_VERTICAL_BADGES = 3

local BOX_PADDING = 4
local BOX_FILL = 0x15120EFF
local BOX_BORDER = 0x4A4034FF

local EMPTY_COLOUR = 0x8F846CFF

Badges.STYLES = {
	positiveTrait = {
		fill = 0x16261AFF,
		border = 0x3E7A4AFF,
		text = 0x8FDB9AFF,
	},
	negativeTrait = {
		fill = 0x2B1414FF,
		border = 0x7A3030FF,
		text = 0xE58A8AFF,
	},
	neutralTrait = {
		fill = 0x26221CFF,
		border = 0x6A5F4EFF,
		text = 0xD3C8AFFF,
	},
	achivementTrait = {
		fill = 0x23162BFF,
		border = 0x6F4590FF,
		text = 0xC9A0E8FF,
	},
	blankTrait = {
		fill = 0x171411FF,
		border = 0x2E2922FF,
		text = 0x8A8070FF,
	},
	neutral = {
		fill = 0x221D17FF,
		border = 0x4A4034FF,
		text = 0xC9BEA4FF,
	},
	buying = {
		fill = 0x16261AFF,
		border = 0x3E7A4AFF,
		text = 0x8FDB9AFF,
	},
	selling = {
		fill = 0x2B1A14FF,
		border = 0x8A4A30FF,
		text = 0xF0A27CFF,
	},
	pending = {
		fill = 0x2E2410FF,
		border = 0x8C6A22FF,
		text = 0xF2C66DFF,
	},
	bad = {
		fill = 0x2B1414FF,
		border = 0x7A3030FF,
		text = 0xE58A8AFF,
	},
}

local BLUE = {
	fill = 0x14202EFF,
	border = 0x3A6EA5FF,
	text = 0x8CC4F5FF,
}

local ORANGE = {
	fill = 0x2B1A14FF,
	border = 0x8A4A30FF,
	text = 0xF0A27CFF,
}

local WHITE = {
	fill = 0x2A2A2AFF,
	border = 0xA8A8A8FF,
	text = 0xF2F2F2FF,
}

Badges.COLOUR_BLIND_STYLES = {
	positiveTrait = BLUE,
	buying = BLUE,
	negativeTrait = ORANGE,
	selling = ORANGE,
	bad = ORANGE,
	achivementTrait = WHITE,
}

-- Checked on every call so toggling the setting applies on the next render
function Badges.getStyle(name)
	if Settings.get("colourBlind") then
		return Badges.COLOUR_BLIND_STYLES[name] or Badges.STYLES[name]
	end

	return Badges.STYLES[name]
end

local function measure(text)
	local succeeded, width = pcall(function()
		return config.Font.MUSEO_SANS_13PT_REGULAR:GetStringWidth(text, false)
	end)

	return succeeded and width or #text * 6
end

local function badgeWidth(text)
	return math.ceil(measure(text)) + BADGE_PADDING * 2
end

local function rectangle(parent, x, y, width, height, colour, fill)
	local rect = prettyui.NewComponent(ui.Rectangle, parent)

	rect:SetPos(x, y)
	rect:SetSize(width, height)
	rect.fill = fill
	rect.rgba = colour
	rect.clickthrough = true

	return rect
end

local function drawBadge(cell, text, x, y, style, tooltip, width, height)
	width = width or badgeWidth(text)
	height = height or BADGE_HEIGHT

	rectangle(cell, x, y, width, height, style.fill, true)
	rectangle(cell, x, y, width, height, style.border, false)

	prettyui.Text.new(cell, {
		text = text,
		x = x,
		y = y,
		width = width,
		height = height,
		font = FONT,
		colour = style.text,
		maxLines = 1,
		alignHorizontal = ui.AlignMode.CENTRE,
		tooltip = tooltip,
	})

	return width
end

local function cleanLabels(labels)
	local out = {}

	for _, label in ipairs(labels or {}) do
		if label ~= nil and label ~= "" and label ~= "-" then
			out[#out + 1] = tostring(label)
		end
	end

	return out
end

local function styleOf(label, options, forceStyle)
	local styleKey = forceStyle or (options.styleFor and options.styleFor(label)) or options.style or "positiveTrait"

	return Badges.getStyle(styleKey) or Badges.getStyle("positiveTrait")
end

local function renderVertical(cell, labels, cellWidth, cellHeight, options)
	local count = #labels
	-- Box is always sized for every slot so all rows match
	local stackHeight = VERTICAL_HEIGHT * MAX_VERTICAL_BADGES + VERTICAL_GAP * (MAX_VERTICAL_BADGES - 1)
	local boxWidth = VERTICAL_WIDTH + BOX_PADDING * 2
	local boxHeight = stackHeight + BOX_PADDING * 2

	local boxX = CELL_INSET
	local boxY = math.max(0, math.floor((cellHeight - boxHeight) / 2))

	-- Box first so the badges draw on top of it
	--rectangle(cell, boxX, boxY, boxWidth, boxHeight, BOX_FILL, true)
	--rectangle(cell, boxX, boxY, boxWidth, boxHeight, BOX_BORDER, false)

	local x = boxX + BOX_PADDING
	local y = boxY + BOX_PADDING

	if count < MAX_VERTICAL_BADGES then
		for i = count + 1, MAX_VERTICAL_BADGES do
			labels[i] = "No Trait"
		end
	end

	for _, label in ipairs(labels) do
		if label == "No Trait" then
			drawBadge(cell, label, x, y, styleOf(label, options, "blankTrait"), nil, VERTICAL_WIDTH, VERTICAL_HEIGHT)
		else
			local style = AnimalTraits.getTraitType(label)

			options.style = style
			drawBadge(cell, label, x, y, styleOf(label, options), nil, VERTICAL_WIDTH, VERTICAL_HEIGHT)
		end

		y = y + VERTICAL_HEIGHT + VERTICAL_GAP
	end
end

local function renderHorizontal(cell, labels, cellWidth, cellHeight, options)
	local x = CELL_INSET
	local y = math.floor((cellHeight - BADGE_HEIGHT) / 2)

	for _, label in ipairs(labels) do
		x = x + drawBadge(cell, label, x, y, styleOf(label, options)) + BADGE_GAP
	end
end

local function renderEmpty(cell, cellWidth, cellHeight, options)
	local text = options.emptyText

	if text == nil or text == "" then
		return
	end

	local width = measure(text)
	local x = math.floor((cellWidth - width) / 2)
	local y = math.floor((cellHeight - BADGE_HEIGHT) / 2)

	drawBadge(cell, text, x, y, styleOf(text, options, "blankTrait"))

	-- prettyui.Text.new(cell, {
	-- 	text = text,
	-- 	x = x,
	-- 	y = y,
	-- 	width = width,
	-- 	height = BADGE_HEIGHT,
	-- 	font = FONT,
	-- 	colour = EMPTY_COLOUR,
	-- 	maxLines = 1,
	-- 	alignHorizontal = ui.AlignMode.CENTRE,
	-- })
end

function Badges.render(cell, labels, cellWidth, cellHeight, options)
	options = options or {}
	labels = cleanLabels(labels)

	if #labels == 0 then
		renderEmpty(cell, cellWidth, cellHeight, options)
		return
	end

	if options.direction == "vertical" then
		renderVertical(cell, labels, cellWidth, cellHeight, options)
	else
		renderHorizontal(cell, labels, cellWidth, cellHeight, options)
	end
end

return Badges