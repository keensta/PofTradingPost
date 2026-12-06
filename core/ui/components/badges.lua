local Badges = {}

--[[
    Badges as found in many UIs now in runescape!

    prettyui doesn't have a badges component so these are built from prettyui.NewComponent so they get
    prettyuis component ID handling

    Badges.render(cell, labels, cellWidth, cellHeight, options)
        labels    - list of strings
        options
            style     - STYLES key used for every badge (default "trait")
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
local EMPTY_COLOUR = 0x8F846CFF

Badges.STYLES = {
	trait = {
		fill = 0x2A231BFF,
		border = 0x6B5530FF,
		text = 0xF2C66DFF,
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

local function drawBadge(cell, text, x, y, style, tooltip)
	local width = badgeWidth(text)

	rectangle(cell, x, y, width, BADGE_HEIGHT, style.fill, true)
	rectangle(cell, x, y, width, BADGE_HEIGHT, style.border, false)

	prettyui.Text.new(cell, {
		text = text,
		x = x,
		y = y,
		width = width,
		height = BADGE_HEIGHT,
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

function Badges.render(cell, labels, cellWidth, cellHeight, options)
	options = options or {}
	labels = cleanLabels(labels)

	if #labels == 0 then
		if options.emptyText ~= nil and options.emptyText ~= "" then
			prettyui.Text.new(cell, {
				text = options.emptyText,
				x = CELL_INSET,
				y = 0,
				width = cellWidth - CELL_INSET * 2,
				height = cellHeight,
				font = FONT,
				colour = EMPTY_COLOUR,
				maxLines = 1,
			})
		end

		return
	end

	local available = cellWidth - CELL_INSET * 2
	local y = math.floor((cellHeight - BADGE_HEIGHT) / 2)

	-- Work out how many fit, keeping room for a "+N" badge if some don't
	local fitCount, used = 0, 0

	for i, label in ipairs(labels) do
		local width = badgeWidth(label) + (i > 1 and BADGE_GAP or 0)
		local remaining = #labels - i
		local reserve = remaining > 0 and (badgeWidth("+" .. remaining) + BADGE_GAP) or 0

		if used + width + reserve > available and i > 1 then
			break
		end

		used = used + width
		fitCount = i
	end

	local x = CELL_INSET

	if options.align == "right" then
		local overflowWidth = fitCount < #labels and (badgeWidth("+" .. (#labels - fitCount)) + BADGE_GAP) or 0
		x = math.max(CELL_INSET, cellWidth - CELL_INSET - used - overflowWidth)
	end

	for i = 1, fitCount do
		local label = labels[i]
		local styleKey = options.styleFor and options.styleFor(label) or options.style or "trait"
		local style = Badges.STYLES[styleKey] or Badges.STYLES.trait

		x = x + drawBadge(cell, label, x, y, style) + BADGE_GAP
	end

	if fitCount < #labels then
		local hidden = {}

		for i = fitCount + 1, #labels do
			hidden[#hidden + 1] = labels[i]
		end

		drawBadge(cell, "+" .. #hidden, x, y, Badges.STYLES.neutral, table.concat(hidden, ", "))
	end
end

return Badges
