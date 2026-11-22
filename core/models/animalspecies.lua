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
        name = "Corbicula Rex",
        variants = {
            "Corbicula Rex",
            "Corbicula Gelum",
            "Corbicula Malum",
            "Corbicula Lucidum",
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
    -- Rabbit
    ["Common Brown Rabbit"] = { item = 43731 },
    ["Rellekkan Cream Rabbit"] = { item = 43597 },
    ["Piscatorian Cottontail Rabbit"] = { item = 43596 },
    ["Jackalope"] = { item = 43734 },

    -- Chicken
    ["Common White Hen"] = { item = 43582 },
    ["Rooster"] = { item = 43588 },
    ["Bandosian Bantam Hen"] = { item = 43584 },
    ["Varrockian Red Hen"] = { item = 43583 },
    ["Oomlie Hen"] = { item = 43585 },
    ["Lizard Chicken"] = { item = 43739 },

    -- Sheep
    ["White Ewe"] = { item = 43631 },
    ["White Ram"] = { item = 43649 },
    ["Black Ewe"] = { item = 43632 },
    ["Black Ram"] = { item = 43650 },
    ["Fallfaced Ewe"] = { item = 43634 },
    ["Fallfaced Ram"] = { item = 43652 },
    ["Springsheared Ewe"] = { item = 43635 },
    ["Springsheared Ram"] = { item = 43653 },
    ["Summerdown Ewe"] = { item = 43636 },
    ["Summerdown Ram"] = { item = 43654 },
    ["Winterwold Ewe"] = { item = 43633 },
    ["Winterwold Ram"] = { item = 43651 },
    ["Golden Ewe"] = { item = 43754 },
    ["Golden Ram"] = { item = 43754 },

    -- Cow
    ["Kandarin Cow"] = { item = 43692 },
    ["Chocolate Cow"] = { item = 43698 },
    ["Strawberry Cow"] = { item = 43695 },
    ["Vanilla Cow"] = { item = 43701 },
    ["Bull"] = { item = 43704 },
    ["Harlequin Cow"] = { item = 43771 },

    -- Chinchompa
    ["Grey Chinchompa"] = { item = 43612 },
    ["Carnivorous Chinchompa"] = { item = 43613 },
    ["Volatile Chinchompa"] = { item = 60673 },
    ["Cobalt Chinchompa"] = { item = 43614 },
    ["Viridian Chinchompa"] = { item = 43615 },
    ["Azure Chinchompa"] = { item = 43616 },
    ["Crimson Chinchompa"] = { item = 43617 },
    ["Crystal Chinchompa"] = { item = 43618 },
    ["Golden Chinchompa"] = { item = 43747 },

    -- Spider
    ["Spirit Spider"] = { item = 43659 },
    ["Night Spider"] = { item = 43662 },
    ["Corpse Spider"] = { item = 43671 },
    ["Ice Spider"] = { item = 43665 },
    ["Fever Spider"] = { item = 43668 },
    ["Giant Spider"] = { item = 43674 },
    ["Araxyte Spider"] = { item = 43677 },

    -- Yak
    ["Fremennik Yak"] = { item = 43707 },
    ["Spirit Yak"] = { item = 43710 },
    ["Sacred Yak"] = { item = 43774 },

    -- Zygomite
    ["Gloomshroom Zygomite"] = { item = 43680 },
    ["Zanarian Zygomite"] = { item = 43683 },
    ["Daemoncap Zygomite"] = { item = 43689 },
    ["Arcspore Zygomite"] = { item = 43686 },
    ["Magical Zygomite"] = { item = 43766 },

    -- Dragon
    ["Green Dragon"] = { item = 43714 },
    ["Blue Dragon"] = { item = 43718 },
    ["Red Dragon"] = { item = 43722 },
    ["Black Dragon"] = { item = 43726 },
    ["Royal Dragon"] = { item = 43730 },

    -- Frog
    ["Common Green Frog"] = { item = 48784 },
    ["Phantasmal Poison Frog"] = { item = 48785 },
    ["Sky-blue Poison Frog"] = { item = 48786 },
    ["Golden Poison Frog"] = { item = 48787 },
    ["Cactoad"] = { item = 48788 },

    -- Salamander
    ["Green Salamander"] = { item = 48892 },
    ["Orange Salamander"] = { item = 48893 },
    ["Red Salamander"] = { item = 48894 },
    ["Black Salamander"] = { item = 48895 },
    ["Wytchfire Salamander"] = { item = 48896 },

    -- Jadinko
    ["Amphibious Jadinko"] = { item = 48793 },
    ["Aquatic Jadinko"] = { item = 48792 },
    ["Camouflaged Jadinko"] = { item = 48798 },
    ["Cannibal Jadinko"] = { item = 48791 },
    ["Carrion Jadinko"] = { item = 48794 },
    ["Common Jadinko"] = { item = 48789 },
    ["Diseased Jadinko"] = { item = 48797 },
    ["Draconic Jadinko"] = { item = 48795 },
    ["Igneous Jadinko"] = { item = 48790 },
    ["Shadow Jadinko"] = { item = 48796 },
    ["Luminous Jadinko"] = { item = 48799 },

    -- Varanusaur
    ["Feral Dinosaur"] = { item = 48800 },
    ["Venomous Dinosaur"] = { item = 48801 },
    ["Ripper Dinosaur"] = { item = 48802 },
    ["Hypnotic Dinosaur"] = { item = 48803 },

    -- Arcane Apoterrasaur
    ["Arcane Apoterrasaur"] = { item = 48816 },
    ["Arcane Apoterrasaur Natura"] = { item = 48817 },
    ["Arcane Apoterrasaur Iratum"] = { item = 48818 },
    ["Arcane Apoterrasaur Lucidum"] = { item = 48819 },

    -- Brutish Dinosaur
    ["Brutish Dinosaur"] = { item = 48808 },
    ["Beach Dinosaur"] = { item = 48809 },
    ["Forest Dinosaur"] = { item = 48810 },
    ["Magnificent Dinosaur"] = { item = 48811 },

    -- Scimitops
    ["Scimitops"] = { item = 48824 },
    ["Scimitops Palus"] = { item = 48825 },
    ["Scimitops Blavum"] = { item = 48826 },
    ["Scimitops Lucidum"] = { item = 48827 },

    -- Bagrada Rex
    ["Bagrada Rex"] = { item = 48832 },
    ["Bagrada Nemus"] = { item = 48833 },
    ["Bagrada Purpura"] = { item = 48834 },
    ["Bagrada Lucidum"] = { item = 48835 },

    -- Spicati Apoterrasaur
    ["Spicati Apoterrasaur"] = { item = 48840 },
    ["Spicati Apoterrasaur Tilia"] = { item = 48841 },
    ["Spicati Apoterrasaur Purpura"] = { item = 48842 },
    ["Spicati Apoterrasaur Lucidum"] = { item = 48843 },

    -- Asciatops
    ["Asciatops"] = { item = 48848 },
    ["Asciatops Acta"] = { item = 48849 },
    ["Asciatops Aurum"] = { item = 48850 },
    ["Asciatops Lucidum"] = { item = 48851 },

    -- Corbicula Rex
    ["Corbicula Rex"] = { item = 48856 },
    ["Corbicula Gelum"] = { item = 48857 },
    ["Corbicula Malum"] = { item = 48858 },
    ["Corbicula Lucidum"] = { item = 48859 },

    -- Oculi Apoterrasaur
    ["Oculi Apoterrasaur"] = { item = 48864 },
    ["Oculi Apoterrasaur Oceanum"] = { item = 48865 },
    ["Oculi Apoterrasaur Glacies"] = { item = 48866 },
    ["Oculi Apoterrasaur Lucidum"] = { item = 48867 },

    -- Malletops
    ["Malletops"] = { item = 48872 },
    ["Malletops Palus"] = { item = 48873 },
    ["Malletops Purpura"] = { item = 48874 },
    ["Malletops Lucidum"] = { item = 48875 },

    -- Pavosaurus Rex
    ["Pavosaurus Rex"] = { item = 48880 },
    ["Pavosaurus Nemus"] = { item = 48881 },
    ["Pavosaurus Desertum"] = { item = 48882 },
    ["Pavosaurus Lucidum"] = { item = 48883 },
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