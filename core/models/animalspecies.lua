local AnimalSpecies = {}

-- An ordered list so the dropdown order never changes between loads.
AnimalSpecies.List = {
    {
        name = "Rabbit",
        variants = {
            "Common Brown Rabbit",
            "Rellekkan Cream Rabbit",
            "Piscatorian Cottontail Rabbit",
            "Jackalope",
        },
    },
    {
        name = "Chicken",
        variants = {
            "Common White Hen",
            "Rooster",
            "Bandosian Bantam Hen",
            "Varrockian Red Hen",
            "Oomlie Hen",
            "Lizard Chicken",
        },
    },
    {
        name = "Sheep",
        variants = {
            "White Ewe",
            "White Ram",
            "Black Ewe",
            "Black Ram",
            "Fallfaced Ewe",
            "Fallfaced Ram",
            "Springsheared Ewe",
            "Springsheared Ram",
            "Summerdown Ewe",
            "Summerdown Ram",
            "Winterwold Ewe",
            "Winterwold Ram",
            "Golden Ewe",
            "Golden Ram",
        },
    },
    {
        name = "Cow",
        variants = {
            "Kandarin Cow",
            "Chocolate Cow",
            "Strawberry Cow",
            "Vanilla Cow",
            "Harlequin Cow",
            "Bull",
        },
    },
    {
        name = "Chinchompa",
        variants = {
            "Grey Chinchompa",
            "Carnivorous Chinchompa",
            "Volatile Chinchompa",
            "Cobalt Chinchompa",
            "Viridian Chinchompa",
            "Azure Chinchompa",
            "Crimson Chinchompa",
            "Crystal Chinchompa",
            "Golden Chinchompa",
        },
    },
    {
        name = "Spider",
        variants = {
            "Spirit Spider",
            "Night Spider",
            "Corpse Spider",
            "Ice Spider",
            "Fever Spider",
            "Giant Spider",
            "Araxyte Spider",
        },
    },
    {
        name = "Yak",
        variants = {
            "Fremennik Yak",
            "Spirit Yak",
            "Sacred Yak",
        },
    },
    {
        name = "Zygomite",
        variants = {
            "Gloomshroom Zygomite",
            "Zanarian Zygomite",
            "Daemoncap Zygomite",
            "Arcspore Zygomite",
            "Magical Zygomite",
        },
    },
    {
        name = "Dragon",
        variants = {
            "Green Dragon",
            "Blue Dragon",
            "Red Dragon",
            "Black Dragon",
            "Royal Dragon",
        },
    },
    {
        name = "Frog",
        variants = {
            "Common Green Frog",
            "Phantasmal Poison Frog",
            "Sky-blue Poison Frog",
            "Golden Poison Frog",
            "Cactoad",
        }
    },
    {
        name = "Salamander",
        variants = {
            "Green Salamander",
            "Orange Salamander",
            "Red Salamander",
            "Black Salamander",
            "Wytchfire Salamander",
        }
    },
    {
        name = "Jadinko",
        variants = {
            "Amphibious Jadinko",
            "Aquatic Jadinko",
            "Camouflaged Jadinko",
            "Cannibal Jadinko",
            "Carrion Jadinko",
            "Common Jadinko",
            "Diseased Jadinko",
            "Draconic Jadinko",
            "Igneous Jadinko",
            "Shadow Jadinko",
            "Luminous Jadinko"
        }
    },
    {
        name = "Varanusaur",
        variants = {
            "Feral Dinosaur",
            "Venomous Dinosaur",
            "Ripper Dinosaur",
            "Hypnotic Dinosaur",
        }
    },
    {
        name = "Arcane Apoterrasaur",
        variants = {
            "Arcane Apoterrasaur",
            "Arcane Apoterrasaur Natura",
            "Arcane Apoterrasaur Iratum",
            "Arcane Apoterrasaur Lucidum",
        }
    },
    {
        name = "Brutish Dinosaur",
        variants = {
            "Brutish Dinosaur",
            "Beach Dinosaur",
            "Forest Dinosaur",
            "Magnificent Dinosaur",
        }
    },
    {
        name = "Scimitops",
        variants = {
            "Scimitops",
            "Scimitops Palus",
            "Scimitops Blavum",
            "Scimitops Lucidum",
        }
    },
    {
        name = "Bagrada Rex",
        variants = {
            "Bagrada Rex",
            "Bagrada Nemus",
            "Bagrada Purpura",
            "Bagrada Lucidum",
        }
    },
    {
        name = "Spicati Apoterrasaur",
        variants = {
            "Spicati Apoterrasaur",
            "Spicati Apoterrasaur Tilia",
            "Spicati Apoterrasaur Purpura",
            "Spicati Apoterrasaur Lucidum",
        }
    },
    {
        name = "Asciatops",
        variants = {
            "Asciatops",
            "Asciatops Acta",
            "Asciatops Aurum",
            "Asciatops Lucidum",
        }
    },
    {
        name = "Corbicule Rex",
        variants = {
            "Corbicule Rex",
            "Corbicule Gelum",
            "Corbicule Malum",
            "Corbicule Lucidum",
        }
    },
    {
        name = "Oculi Apoterrasaur",
        variants = {
            "Oculi Apoterrasaur",
            "Oculi Apoterrasaur Oceanum",
            "Oculi Apoterrasaur Glacies",
            "Oculi Apoterrasaur Lucidum",
        }
    },
    {
        name = "Malletops",
        variants = {
            "Malletops",
            "Malletops Palus",
            "Malletops Purpura",
            "Malletops Lucidum",
        }
    },
    {
        name = "Pavosaurus Rex",
        variants = {
            "Pavosaurus Rex",
            "Pavosaurus Nemus",
            "Pavosaurus Desertum",
            "Pavosaurus Lucidum",
        }
    }
}

AnimalSpecies.Icons = {
    ["Common Brown Rabbit"] = { item = 43731 }
}

function AnimalSpecies.getIcon(variant)
    return AnimalSpecies.Icons[variant]
end

-- Species names in display order.
function AnimalSpecies.getSpeciesNames()
    local names = {}
    for i, species in ipairs(AnimalSpecies.List) do names[i] = species.name end
    return names
end

function AnimalSpecies.getVariants(speciesName)
    for _, species in ipairs(AnimalSpecies.List) do
        if species.name == speciesName then return species.variants end
    end
    
    return {}
end

return AnimalSpecies