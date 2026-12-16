local AnimalTraits = {}

local ALL = nil

local YAK = { "Yak" }
local CHICKEN = { "Chicken" }
local RABBIT = { "Rabbit" }
local COW = { "Cow" }
local CHINCHOMPA = { "Chinchompa" }
local SPIDER = { "Spider" }
local DRAGON = { "Dragon" }

--[[
    Sheep and Zygomite share traits with ROOT Animals so 
    have been grouped into that same list to apply them traits below.
]]
local ROOT_ANIMALS = {
	"Sheep",
	"Zygomite",
	"Frog",
	"Salamander",
	"Jadinko",
	"Varanusaur",
	"Arcane Apoterrasaur",
	"Brutish Dinosaur",
	"Scimitops",
	"Bagrada Rex",
	"Spicati Apoterrasaur",
	"Asciatops",
	"Corbicule Rex",
	"Oculi Apoterrasaur",
	"Malletops",
	"Pavosaurus Rex",
}

local S1, S2, S3 = { 1 }, { 2 }, { 3 }
local S12, S23, S123 = { 1, 2 }, { 2, 3 }, { 1, 2, 3 }

-- { trait, slots, species } in alphabetical order, so dropdowns come out sorted.
local RULES = {
	{ "Baroo", S123, YAK },
	{ "Baroo Baroo", S123, YAK },
	{ "Baroo?", S123, YAK },
	{ "Big Boned", S12, ALL },
	{ "Butterface", S3, ALL },
	{ "Chaotic", S123, CHICKEN },
	{ "Charmed", S23, ALL },
	{ "Chatty", S2, ALL },
	{ "Chief", S123, RABBIT },
	{ "Chocolatey Goodness", S123, COW },
	{ "Constipated", S1, ALL },
	{ "Curvy", S3, ALL },
	{ "Enigmatic", S123, ROOT_ANIMALS },
	{ "Evil", S2, ALL },
	{ "Exalted", S3, ALL },
	{ "Fearless", S123, RABBIT },
	{ "Fortunate", S3, ALL },
	{ "Freak of Nature", S3, ALL },
	{ "Frost Breath", S123, DRAGON },
	{ "Fussy Eater", S1, ALL },
	{ "Genetic Inferiority", S1, ALL },
	{ "Genetic Instability", S23, ALL },
	{ "Genetic Mutation", S123, ALL },
	{ "Genius", S2, ALL },
	{ "Giver", S123, ALL },
	{ "Glistening", S23, ALL },
	{ "Glorious", S123, CHINCHOMPA },
	{ "Golden Gift", S3, ALL },
	{ "Good", S2, ALL },
	{ "Good Breeding", S23, ALL },
	{ "Handsome", S12, ALL },
	{ "Hyperactive", S12, ALL },
	{ "Immune", S23, ALL },
	{ "Incy", S123, SPIDER },
	{ "Insane", S2, ALL },
	{ "Jovial", S12, ALL },
	{ "Joyful", S123, ALL },
	{ "Lawful", S123, CHICKEN },
	{ "Limited Efficiency", S3, ALL },
	{ "Lithe", S3, ALL },
	{ "Loyal", S123, ROOT_ANIMALS },
	{ "Lucky", S123, ALL },
	{ "Mysterious", S23, ALL },
	{ "Neutral", S123, CHICKEN },
	{ "Nice but Dim", S3, ALL },
	{ "Nightmare", S123, SPIDER },
	{ "Nuclear", S123, CHINCHOMPA },
	{ "Old at Heart", S1, ALL },
	{ "Owsla", S123, RABBIT },
	{ "Perfected", S23, ALL },
	{ "Plain", S1, ALL },
	{ "Poisonous Breath", S123, DRAGON },
	{ "Prize Specimen", S3, ALL },
	{ "Producer", S123, ALL },
	{ "Radiant", S3, ALL },
	{ "Ravensworn", S2, ALL },
	{ "Regular", S1, ALL },
	{ "Robust", S12, ALL },
	{ "Shock Breath", S123, DRAGON },
	{ "Sickly", S1, ALL },
	{ "Slowpoke", S1, ALL },
	{ "Smelly", S2, ALL },
	{ "Sparkling", S123, ALL },
	{ "Stingy", S1, ALL },
	{ "Strawberry", S123, COW },
	{ "Stressed", S1, ALL },
	{ "Strong Genes", S23, ALL },
	{ "Studly", S123, ALL },
	{ "Sullen", S1, ALL },
	{ "Surly", S1, ALL },
	{ "Taker", S1, ALL },
	{ "Touch of Vanilla", S123, COW },
	{ "Unlucky for Some", S3, ALL },
	{ "Unstable", S123, CHINCHOMPA },
	{ "Virile", S12, ALL },
	{ "Whimsical", S123, ROOT_ANIMALS },
	{ "Wincy", S123, SPIDER },
	{ "Young at Heart", S1, ALL },
}
--TODO Sort out which trait should be what. 
local TRAIT_TYPES = {
	["Baroo"] = "positiveTrait",
	["Baroo Baroo"] = "negativeTrait",
	["Baroo?"] = "negativeTrait",
	["Big Boned"] = "positiveTrait",
	["Butterface"] = "positiveTrait",
	["Chaotic"] = "positiveTrait",
	["Charmed"] = "positiveTrait",
	["Chatty"] = "positiveTrait",
	["Chief"] = "positiveTrait",
	["Chocolatey Goodness"] = "positiveTrait",
	["Constipated"] = "negativeTrait",
	["Curvy"] = "positiveTrait",
	["Enigmatic"] = "positiveTrait",
	["Evil"] = "positiveTrait",
	["Exalted"] = "positiveTrait",
	["Fearless"] = "positiveTrait",
	["Fortunate"] = "positiveTrait",
	["Freak of Nature"] = "positiveTrait",
	["Frost Breath"] = "positiveTrait",
	["Fussy Eater"] = "positiveTrait",
	["Genetic Inferiority"] = "positiveTrait",
	["Genetic Instability"] = "positiveTrait",
	["Genetic Mutation"] = "positiveTrait",
	["Genius"] = "positiveTrait",
	["Giver"] = "positiveTrait",
	["Glistening"] = "positiveTrait",
	["Glorious"] = "positiveTrait",
	["Golden Gift"] = "positiveTrait",
	["Good"] = "positiveTrait",
	["Good Breeding"] = "positiveTrait",
	["Handsome"] = "positiveTrait",
	["Hyperactive"] = "positiveTrait",
	["Immune"] = "positiveTrait",
	["Incy"] = "positiveTrait",
	["Insane"] = "positiveTrait",
	["Jovial"] = "positiveTrait",
	["Joyful"] = "positiveTrait",
	["Lawful"] = "positiveTrait",
	["Limited Efficiency"] = "positiveTrait",
	["Lithe"] = "positiveTrait",
	["Loyal"] = "positiveTrait",
	["Lucky"] = "positiveTrait",
	["Mysterious"] = "positiveTrait",
	["Neutral"] = "positiveTrait",
	["Nice but Dim"] = "positiveTrait",
	["Nightmare"] = "positiveTrait",
	["Nuclear"] = "positiveTrait",
	["Old at Heart"] = "positiveTrait",
	["Owsla"] = "positiveTrait",
	["Perfected"] = "positiveTrait",
	["Plain"] = "positiveTrait",
	["Poisonous Breath"] = "positiveTrait",
	["Prize Specimen"] = "positiveTrait",
	["Producer"] = "positiveTrait",
	["Radiant"] = "positiveTrait",
	["Ravensworn"] = "positiveTrait",
	["Regular"] = "positiveTrait",
	["Robust"] = "positiveTrait",
	["Shock Breath"] = "positiveTrait",
	["Sickly"] = "positiveTrait",
	["Slowpoke"] = "positiveTrait",
	["Smelly"] = "positiveTrait",
	["Sparkling"] = "positiveTrait",
	["Stingy"] = "positiveTrait",
	["Strawberry"] = "positiveTrait",
	["Stressed"] = "positiveTrait",
	["Strong Genes"] = "positiveTrait",
	["Studly"] = "positiveTrait",
	["Sullen"] = "positiveTrait",
	["Surly"] = "positiveTrait",
	["Taker"] = "positiveTrait",
	["Touch of Vanilla"] = "positiveTrait",
	["Unlucky for Some"] = "positiveTrait",
	["Unstable"] = "positiveTrait",
	["Virile"] = "positiveTrait",
	["Whimsical"] = "positiveTrait",
	["Wincy"] = "negativeTrait",
	["Young at Heart"] = "positiveTrait",
}

function AnimalTraits.getTraitType(traitName)
	return TRAIT_TYPES[traitName] or "positiveTrait"
end

local function contains(list, value)
	for _, item in ipairs(list) do
		if item == value then
			return true
		end
	end

	return false
end

local function allows(rule, speciesName, slotIndex)
	if not contains(rule[2], slotIndex) then
		return false
	end

	return rule[3] == nil or contains(rule[3], speciesName)
end

local optionCache = {}

-- Trait names a species can have in a slot (1-3), alphabetical. Cached, don't edit the returned table.
function AnimalTraits.getOptions(speciesName, slotIndex)
	local key = tostring(speciesName) .. ":" .. tostring(slotIndex)
	local options = optionCache[key]

	if options ~= nil then
		return options
	end

	options = {}

	for _, rule in ipairs(RULES) do
		if allows(rule, speciesName, slotIndex) then
			options[#options + 1] = rule[1]
		end
	end

	optionCache[key] = options

	return options
end

function AnimalTraits.isValid(traitName, slotIndex, speciesName)
	for _, rule in ipairs(RULES) do
		if rule[1] == traitName then
			return allows(rule, speciesName, slotIndex)
		end
	end

	return false
end

return AnimalTraits
