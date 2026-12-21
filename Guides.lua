local _, ns = ...

-- Leveling guides for the crafter alts, from wow-professions.com's Forever
-- guides (synced to the pages' own text every Monday; last sync 2026-12-21;
-- none of them carries a beta/untested note any more). `uses` lists everything a step consumes
-- in total; only the mats in `mats` are routed between alts, the vendor
-- items (vials, thread, flux, dye) just show on the guide panel.
-- Steps with a `choice` only count when that option is picked
-- (/mb path <choice> <option>; the first option is the default). A step can
-- name one `option` or a list of `options`. `makes` credits items a step
-- produces that a later step uses; `madeFrom` turns an in-between item the
-- crafter is short of back into the raw mats it's made from (one source, or
-- a list of them). Gathering guides (Mining) have `zones` steps instead of
-- crafts, and `window` names the trade window they dock to.
--
-- Update from:
--   https://www.wow-professions.com/forever/alchemy-leveling-guide
--   https://www.wow-professions.com/forever/leatherworking-leveling-guide
--   https://www.wow-professions.com/forever/tailoring-leveling-guide
--   https://www.wow-professions.com/forever/enchanting-leveling-guide
--   https://www.wow-professions.com/forever/blacksmithing-leveling-guide
--   https://www.wow-professions.com/forever/mining-leveling-guide
--   https://www.wow-professions.com/forever/cooking-leveling-guide   (panel only)
--   https://www.wow-professions.com/forever/first-aid-leveling-guide (panel only)
--   https://www.wow-professions.com/forever/fishing-leveling-guide   (panel only)

-- Herbs
local PEACEBLOOM, SILVERLEAF, MAGEROYAL, EARTHROOT, BRIARTHORN = 2447, 765, 785, 2449, 2450
local STRANGLEKELP, KINGSBLOOD, LIFEROOT, ARTHAS_TEARS = 3820, 3356, 3357, 8836
local SUNGRASS, BLINDWEED, FIREFIN, PURPLE_LOTUS = 8838, 8839, 6359, 8831
local FIRE_OIL, ELIXIR_WISDOM = 6371, 3383
local KHADGARS_WHISKER, FIREBLOOM, GOLDTHORN = 3358, 4625, 3821
local STONESCALE_EEL, STONESCALE_OIL = 13422, 13423 -- eel is fished; 1 eel makes 2 oil

-- Leather
local SCRAPS, LIGHT_LEATHER, LIGHT_HIDE, MEDIUM_LEATHER, MEDIUM_HIDE = 2934, 2318, 783, 2319, 4232
local HEAVY_LEATHER, HEAVY_HIDE, THICK_LEATHER, RUGGED_LEATHER = 4234, 4235, 4304, 8170
local CURED_LIGHT, CURED_MEDIUM, CURED_HEAVY, FINE_BELT = 4231, 4233, 4236, 4246

-- Cloth and bolts
local LINEN, WOOL, SILK, MAGEWEAVE = 2589, 2592, 4306, 4338
local BOLT_LINEN, BOLT_WOOL, BOLT_SILK, BOLT_MAGEWEAVE = 2996, 2997, 4305, 4339
local RUNECLOTH, BOLT_RUNECLOTH = 14047, 14048
local IRONWEB_SILK = 14227

-- Enchanting mats
local STRANGE_DUST, SOUL_DUST, VISION_DUST, DREAM_DUST, ILLUSION_DUST = 10940, 11083, 11137, 11176, 16204
local LESSER_MAGIC, GREATER_ASTRAL, GREATER_MYSTIC, LESSER_NETHER, GREATER_ETERNAL = 10938, 11082, 11135, 11174, 16203
local SMALL_BRILLIANT, LARGE_BRILLIANT = 14343, 14344
local SHADOWGEM, IRIDESCENT_PEARL, BLACK_PEARL, GOLDEN_PEARL = 1210, 5500, 7971, 13926
local COPPER_ROD, SILVER_ROD, GOLDEN_ROD, TRUESILVER_ROD, ARCANITE_ROD = 6217, 6338, 11128, 11144, 16206
local MOTE_OF_MAGIC = 247786 -- Forever-only vendor reagent

-- Ore, bars and stone
local COPPER_ORE, TIN_ORE, SILVER_ORE, IRON_ORE, GOLD_ORE, MITHRIL_ORE = 2770, 2771, 2775, 2772, 2776, 3858
local COPPER_BAR, TIN_BAR, BRONZE_BAR, SILVER_BAR, IRON_BAR, GOLD_BAR = 2840, 3576, 2841, 2842, 3575, 3577
local STEEL_BAR, MITHRIL_BAR, THORIUM_BAR, TRUESILVER_BAR = 3859, 3860, 12359, 6037
local THORIUM_ORE, TRUESILVER_ORE = 10620, 7911
local ROUGH_STONE, COARSE_STONE, HEAVY_STONE, SOLID_STONE, DENSE_STONE = 2835, 2836, 2838, 7912, 12365
local ROUGH_GS, COARSE_GS, HEAVY_GS, SOLID_GS, DENSE_GS = 3470, 3478, 3486, 7966, 12644
local CITRINE, STAR_RUBY, AQUAMARINE = 3864, 7910, 7909
local HEART_OF_FIRE, RED_POWER_CRYSTAL = 7077, 11186
local LESSER_MOONSTONE, CORE_OF_EARTH, BLUE_POWER_CRYSTAL = 1705, 7075, 11184

-- Vendor items
local EMPTY_VIAL, LEADED_VIAL, CRYSTAL_VIAL = 3371, 3372, 8925
local SALT, COARSE_THREAD, FINE_THREAD, SILKEN_THREAD, HEAVY_SILKEN_THREAD = 4289, 2320, 2321, 4291, 8343
local GRAY_DYE, RED_DYE, GREEN_DYE, BLACK_DYE, BLUE_DYE = 4340, 2604, 2605, 2325, 6260
local RUNE_THREAD = 14341
local MOSS_AGATE, IRON_BUCKLE = 1206, 7071
local MAPLE_SEED, STRANGLETHORN_SEED, SIMPLE_WOOD = 17034, 17035, 4470
local WEAK_FLUX, STRONG_FLUX, COAL = 2880, 3466, 3857

-- Trainer ranks. Learn the next rank once you reach `skill`, before you hit
-- the cap; `max` is the new cap it gives.
local function ranks(journeyman, expert, artisan)
	return {
		{ name = "Journeyman", skill = 50, level = 10, max = 150, trainers = journeyman },
		{ name = "Expert", skill = 125, level = 20, max = 225, cost = "50s", trainers = expert },
		{ name = "Artisan", skill = 200, level = 35, max = 300, trainers = artisan },
	}
end

ns.GUIDES = {
	{
		key = "alchemy", name = "Alchemy", skillLine = 171, top = 300,
		choices = {
			oil = { "fireoil", "manapot", label = "130-165" },
			eel = { "stonescale", "manapot", label = "250-300" },
		},
		mats = { PEACEBLOOM, SILVERLEAF, MAGEROYAL, EARTHROOT, BRIARTHORN, STRANGLEKELP, FIREFIN,
			KINGSBLOOD, LIFEROOT, KHADGARS_WHISKER, SUNGRASS, GOLDTHORN, BLINDWEED, STONESCALE_EEL },
		madeFrom = { [FIRE_OIL] = { FIREFIN, 1 }, [STONESCALE_OIL] = { STONESCALE_EEL, 0.5 } }, -- 1 eel = 2 oil
		ranks = ranks(
			{ Horde = "Yelmak (Orgrimmar), Doctor Marsh (Undercity), Bena Winterhoof (Thunder Bluff)",
			  Alliance = "Lilyssia Nightbreeze (Stormwind), Tally Berryfizz (Ironforge), Sylvanna Forestmoon (Darnassus)" },
			{ Horde = "Doctor Herbert Halsey (Undercity), Master Mycologist Shurome (Felwood, both factions)",
			  Alliance = "Ainethil (Darnassus), Master Mycologist Shurome (Felwood, both factions)" },
			{ Horde = "Rogvar (Stonard, Swamp of Sorrows), Master Mycologist Shurome (Felwood, both factions)",
			  Alliance = "Kylanna Windwhisper (Feathermoon Stronghold, Feralas), Master Mycologist Shurome (Felwood, both factions)" }),
		steps = {
			{ lo = 1,   hi = 11,  crafts = 10, recipe = "Elixir of Minor Force", uses = { [SILVERLEAF] = 10, [EMPTY_VIAL] = 10 },
				note = "Vials: Alchemy or Trade Supply vendor, most trainers have one nearby." },
			{ lo = 11,  hi = 56,  crafts = 45, recipe = "Elixir of Minor Defense", uses = { [SILVERLEAF] = 45, [PEACEBLOOM] = 45, [EMPTY_VIAL] = 45 } },
			{ lo = 56,  hi = 70,  crafts = 15, recipe = "Minor Mana Potion", uses = { [MAGEROYAL] = 15, [PEACEBLOOM] = 15, [EMPTY_VIAL] = 15 } },
			{ lo = 70,  hi = 90,  crafts = 23, recipe = "Elixir of Minor Fortitude", uses = { [EARTHROOT] = 46, [PEACEBLOOM] = 23, [EMPTY_VIAL] = 23 },
				note = "Learn Journeyman first or you stop at 75. With Recipe: Rage Potion (limited supply: Hagrus in Orgrimmar, Ranik in Ratchet, Xandar Goodbeard in Loch Modan, or the AH), 20 Rage Potions work instead (20 Sharp Claw, 20 Briarthorn): orange to 90." },
			{ lo = 90,  hi = 120, crafts = 30, recipe = "Elixir of Wisdom", uses = { [MAGEROYAL] = 30, [BRIARTHORN] = 60, [EMPTY_VIAL] = 30 } },
			{ lo = 120, hi = 130, crafts = 10, recipe = "Lesser Mana Potion", uses = { [MAGEROYAL] = 10, [STRANGLEKELP] = 10, [EMPTY_VIAL] = 10 } },
			{ lo = 130, hi = 150, crafts = 20, recipe = "Fire Oil", choice = "oil", option = "fireoil",
				uses = { [FIREFIN] = 40, [EMPTY_VIAL] = 20 }, makes = { [FIRE_OIL] = 40 },
				note = "2 oils per craft. Keep 32 for the Elixir of Fire Power at 150." },
			{ lo = 130, hi = 150, crafts = 20, recipe = "Lesser Mana Potion", choice = "oil", option = "manapot",
				uses = { [MAGEROYAL] = 20, [STRANGLEKELP] = 20, [EMPTY_VIAL] = 20 } },
			{ lo = 150, hi = 166, crafts = 16, recipe = "Elixir of Fire Power", choice = "oil", option = "fireoil",
				uses = { [FIRE_OIL] = 32, [KINGSBLOOD] = 16, [LEADED_VIAL] = 16 }, note = "Uses the Fire Oil you kept." },
			{ lo = 150, hi = 166, crafts = 22, recipe = "Lesser Mana Potion", choice = "oil", option = "manapot",
				uses = { [MAGEROYAL] = 22, [STRANGLEKELP] = 22, [EMPTY_VIAL] = 22 } },
			{ lo = 166, hi = 195, crafts = 35, recipe = "Mana Potion", uses = { [STRANGLEKELP] = 35, [KINGSBLOOD] = 35, [LEADED_VIAL] = 35 },
				note = "Only the Expert trainers teach this one." },
			{ lo = 195, hi = 225, crafts = 36, recipe = "Nature Protection Potion", uses = { [LIFEROOT] = 36, [STRANGLEKELP] = 36, [LEADED_VIAL] = 36 },
				note = "Recipe is bind on pickup, buy it on this alt: Bronk or Logannas (Feralas), Glyx Brewright (Stranglethorn), Alchemist Pestlezugg (Tanaris)." },
			-- The page's 225-300 list also carries one Philosopher's Stone (4 Iron Bar, 1 Black
			-- Vitriol, 4 Purple Lotus, 4 Firebloom). It is for transmutes, not a leveling step,
			-- so it is in the note here and not in `uses`.
			{ lo = 225, hi = 235, crafts = 31, recipe = "Nature Protection Potion", uses = { [LIFEROOT] = 31, [STRANGLEKELP] = 31, [LEADED_VIAL] = 31 },
				note = "Artisan first. Green for the last 5 points. For transmutes, make a Philosopher's Stone now or later (4 Iron Bar, 1 Black Vitriol, 4 Purple Lotus, 4 Firebloom; recipe: Alchemist Pestlezugg, Tanaris). With the stone and his Transmute: Iron to Gold and Mithril to Truesilver recipes you can level to 240 on transmutes instead: a point each, one of each an hour." },
			{ lo = 235, hi = 240, crafts = 5,  recipe = "Elixir of Greater Intellect",
				uses = { [BLINDWEED] = 5, [KHADGARS_WHISKER] = 5, [CRYSTAL_VIAL] = 5 },
				note = "Only the Artisan trainers teach this one, not the Expert trainers. They teach every recipe from here to 265." },
			{ lo = 240, hi = 250, crafts = 10, recipe = "Elixir of Greater Agility",
				uses = { [SUNGRASS] = 10, [GOLDTHORN] = 10, [CRYSTAL_VIAL] = 10 } },
			{ lo = 250, hi = 260, crafts = 47, recipe = "Stonescale Oil", choice = "eel", option = "stonescale",
				uses = { [STONESCALE_EEL] = 47, [LEADED_VIAL] = 47 }, makes = { [STONESCALE_OIL] = 94 },
				note = "2 oils per craft. Keep them: the elixirs at 265 use 88." },
			{ lo = 260, hi = 265, crafts = 9,  recipe = "Elixir of Greater Agility", choice = "eel", option = "stonescale",
				uses = { [SUNGRASS] = 9, [GOLDTHORN] = 9, [CRYSTAL_VIAL] = 9 } },
			{ lo = 250, hi = 265, crafts = 21, recipe = "Elixir of Greater Intellect", choice = "eel", option = "manapot",
				uses = { [BLINDWEED] = 21, [KHADGARS_WHISKER] = 21, [CRYSTAL_VIAL] = 21 },
				note = "For when Stonescale Eel is dear. About 21 gets you to 265." },
			-- The vendor item is "Recipe: Elixir of Superior Defense" (13478), but the guide says
			-- it teaches the Elixir of Greater Defense in Forever (spell 17554; "probably a bug"),
			-- and the panel finds a recipe by its name in the trade window, so that name is used.
			-- The Greater Stoneshield Potion alternative (280-300) is in the note, not the totals.
			{ lo = 265, hi = 300, crafts = 44, recipe = "Elixir of Greater Defense", choice = "eel", option = "stonescale",
				uses = { [STONESCALE_OIL] = 88, [SUNGRASS] = 44, [CRYSTAL_VIAL] = 44 },
				note = "Uses the Stonescale Oil you kept. Yellow from 280, so expect a few extra. Buy Recipe: Elixir of Superior Defense from Kor'geld (Orgrimmar) or Soolie Berryfizz (Ironforge): the recipe has a different name, but it teaches this elixir. With Recipe: Greater Stoneshield Potion (AH) you save 29 Sungrass: 15 elixirs to 280, then 21 Greater Stoneshield Potions (63 Stonescale Oil, 21 Thorium Ore, 21 Crystal Vial)." },
			{ lo = 265, hi = 300, crafts = 55, recipe = "Superior Mana Potion", choice = "eel", option = "manapot",
				uses = { [SUNGRASS] = 110, [BLINDWEED] = 110, [CRYSTAL_VIAL] = 55 },
				note = "Recipe: Algernon (Undercity) or Ulthir (Darnassus)." },
		},
	},
	{
		key = "leatherworking", name = "Leatherworking", skillLine = 165, top = 300,
		-- hides: the guide's main route cures hides; "nohide" is its alternative recipe at
		-- each of those steps (one switch for Light, Medium and Heavy Hides together).
		choices = {
			hides = { "hide", "nohide", label = "30-175" },
		},
		-- Runecloth drops for everyone, so it is routed here too (the Tailor
		-- gets first call: guide order decides).
		mats = { SCRAPS, LIGHT_LEATHER, LIGHT_HIDE, MEDIUM_LEATHER, MEDIUM_HIDE, HEAVY_LEATHER, HEAVY_HIDE, THICK_LEATHER,
			RUGGED_LEATHER, RUNECLOTH },
		madeFrom = {
			[CURED_LIGHT] = { LIGHT_HIDE, 1 }, [CURED_MEDIUM] = { MEDIUM_HIDE, 1 },
			[CURED_HEAVY] = { HEAVY_HIDE, 1 }, [FINE_BELT] = { LIGHT_LEATHER, 6 },
		},
		ranks = ranks(
			{ Horde = "Karolek (Orgrimmar), Arthur Moore (Undercity), Tarn (Thunder Bluff), Emerii Tallgust (Zephras Isle)",
			  Alliance = "Simon Tanner (Stormwind), Fimble Finespindle (Ironforge), Faldron (Darnassus), Emerii Tallgust (Zephras Isle)" },
			{ Horde = "Una (Thunder Bluff)", Alliance = "Telonis (Darnassus)" },
			{ Horde = "Hahrana Ironhide (Camp Mojache, Feralas)", Alliance = "Drakk Stonehand (Aerie Peak, Hinterlands)" }),
		steps = {
			{ lo = 1,   hi = 30,  crafts = 35, recipe = "Light Leather", uses = { [SCRAPS] = 105 }, makes = { [LIGHT_LEATHER] = 35 } },
			{ lo = 30,  hi = 40,  crafts = 10, recipe = "Cured Light Hide", choice = "hides", option = "hide",
				uses = { [LIGHT_HIDE] = 10, [SALT] = 10 }, makes = { [CURED_LIGHT] = 10 },
				note = "Keep all 10 for the Embossed Leather Pants at 70. Salt, thread and dye: Leatherworking Supply vendor by the trainer (in Elwynn, Tharynn Bouden in Goldshire; in Tirisfal, Abigail Shiel in Brill)." },
			{ lo = 30,  hi = 40,  crafts = 14, recipe = "Light Armor Kit", choice = "hides", option = "nohide", uses = { [LIGHT_LEATHER] = 14 },
				note = "For when you have no Light Hides. Thread and dye: Leatherworking Supply vendor by the trainer." },
			{ lo = 40,  hi = 70,  crafts = 30, recipe = "Embossed Leather Gloves", uses = { [LIGHT_LEATHER] = 90, [COARSE_THREAD] = 60 } },
			{ lo = 70,  hi = 80,  crafts = 10, recipe = "Embossed Leather Pants", choice = "hides", option = "hide",
				uses = { [CURED_LIGHT] = 10, [LIGHT_LEATHER] = 60, [COARSE_THREAD] = 20 },
				note = "Learn Journeyman first or you stop at 75." },
			{ lo = 70,  hi = 80,  crafts = 14, recipe = "Embossed Leather Gloves", choice = "hides", option = "nohide",
				uses = { [LIGHT_LEATHER] = 42, [COARSE_THREAD] = 28 }, note = "Learn Journeyman first or you stop at 75." },
			{ lo = 80,  hi = 95,  crafts = 20, recipe = "Cured Medium Hide", choice = "hides", option = "hide",
				uses = { [MEDIUM_HIDE] = 20, [SALT] = 20 }, makes = { [CURED_MEDIUM] = 20 },
				note = "Keep all 20 for the Dark Leather Belts at 105." },
			{ lo = 80,  hi = 95,  crafts = 19, recipe = "Fine Leather Belt", choice = "hides", option = "nohide",
				uses = { [LIGHT_LEATHER] = 114, [COARSE_THREAD] = 38 } },
			{ lo = 95,  hi = 105, crafts = 22, recipe = "Fine Leather Belt", uses = { [LIGHT_LEATHER] = 132, [COARSE_THREAD] = 44 },
				makes = { [FINE_BELT] = 22 }, note = "Keep 20 belts for the Dark Leather Belts at 105." },
			{ lo = 105, hi = 125, crafts = 20, recipe = "Dark Leather Belt", choice = "hides", option = "hide",
				uses = { [FINE_BELT] = 20, [CURED_MEDIUM] = 20, [FINE_THREAD] = 40, [GRAY_DYE] = 20 } },
			{ lo = 105, hi = 120, crafts = 16, recipe = "Dark Leather Pants", choice = "hides", option = "nohide",
				uses = { [MEDIUM_LEATHER] = 192, [GRAY_DYE] = 16, [FINE_THREAD] = 16 } },
			{ lo = 120, hi = 125, crafts = 5,  recipe = "Hillman's Leather Gloves", choice = "hides", option = "nohide",
				uses = { [MEDIUM_LEATHER] = 70, [FINE_THREAD] = 20 } },
			{ lo = 125, hi = 130, crafts = 8,  recipe = "Heavy Leather", uses = { [MEDIUM_LEATHER] = 40 }, makes = { [HEAVY_LEATHER] = 8 } },
			{ lo = 130, hi = 143, crafts = 25, recipe = "Cured Heavy Hide", choice = "hides", option = "hide",
				uses = { [HEAVY_HIDE] = 25, [SALT] = 75 }, makes = { [CURED_HEAVY] = 25 },
				note = "Keep them: 15 for the Barbaric Shoulders at 150, 10 for the Guardian Gloves at 165." },
			{ lo = 143, hi = 150, crafts = 8,  recipe = "Hillman's Leather Gloves", choice = "hides", option = "hide",
				uses = { [MEDIUM_LEATHER] = 112, [FINE_THREAD] = 32 } },
			{ lo = 130, hi = 150, crafts = 21, recipe = "Hillman's Leather Gloves", choice = "hides", option = "nohide",
				uses = { [MEDIUM_LEATHER] = 294, [FINE_THREAD] = 84 } },
			{ lo = 150, hi = 165, crafts = 15, recipe = "Barbaric Shoulders", choice = "hides", option = "hide",
				uses = { [HEAVY_LEATHER] = 120, [CURED_HEAVY] = 15, [FINE_THREAD] = 30 },
				note = "Only the Expert trainers teach this one. Learn Expert there too, or you stop at 150." },
			{ lo = 150, hi = 165, crafts = 15, recipe = "Barbaric Leggings", choice = "hides", option = "nohide",
				uses = { [HEAVY_LEATHER] = 150, [MOSS_AGATE] = 15, [FINE_THREAD] = 30 },
				note = "Pattern (bind on pickup): Jandia (Freewind Post) or Lardan (Astranaar). Moss Agate: the AH. Learn Expert first, or you stop at 150." },
			{ lo = 165, hi = 175, crafts = 10, recipe = "Guardian Gloves", choice = "hides", option = "hide",
				uses = { [HEAVY_LEATHER] = 40, [CURED_HEAVY] = 10, [SILKEN_THREAD] = 10 } },
			{ lo = 165, hi = 175, crafts = 10, recipe = "Barbaric Harness", choice = "hides", option = "nohide",
				uses = { [HEAVY_LEATHER] = 140, [FINE_THREAD] = 20, [IRON_BUCKLE] = 10 } },
			{ lo = 175, hi = 185, crafts = 10, recipe = "Barbaric Harness",
				uses = { [HEAVY_LEATHER] = 140, [FINE_THREAD] = 20, [IRON_BUCKLE] = 10 },
				note = "Iron Buckles: a Blacksmith makes them, or the AH. None around? 10 Thick Armor Kits instead (50 Thick Leather, 10 Silken Thread)." },
			{ lo = 185, hi = 205, crafts = 22, recipe = "Nightscape Headband", uses = { [THICK_LEATHER] = 110, [SILKEN_THREAD] = 44 } },
			{ lo = 205, hi = 235, crafts = 36, recipe = "Nightscape Pants", uses = { [THICK_LEATHER] = 504, [SILKEN_THREAD] = 144 },
				note = "Only the Artisan trainers teach this one, not the Expert trainers. Learn Artisan there too, or you stop at 225. Nightscape Boots work too, but vendor for less." },
			-- 235-300. Rugged Leather: 974 in all; Runecloth: 490.
			-- The guide's pick is Blue Suede Shoes (pattern off the AH). Its alternatives are in the
			-- note: Tooled Leather Boots (the other AH pattern, a little less leather) and Wicked
			-- Leather Gauntlets (vendor pattern, same leather with Black Dye for Blue).
			{ lo = 235, hi = 265, crafts = 36, recipe = "Blue Suede Shoes",
				uses = { [RUGGED_LEATHER] = 288, [BLUE_DYE] = 36, [RUNE_THREAD] = 36 },
				note = "Check the AH for Pattern: Blue Suede Shoes and Pattern: Tooled Leather Boots and buy the cheaper one, if it's under 13g. With the boots pattern: 5 Wicked Leather Gauntlets to 240, then 27 Tooled Leather Boots (256 Rugged Leather, 5 Black Dye, 27 Orange Dye, 32 Rune Thread in all). Can't get either? 36 Wicked Leather Gauntlets instead (same leather as the shoes, Black Dye for Blue; they vendor for a lot less). Gauntlets pattern: Werg Thickblade (Tirisfal Glades) or Leonard Porter (Western Plaguelands). Dye and Rune Thread: Tailoring/Leatherworking Supply vendor." },
			{ lo = 265, hi = 300, crafts = 49, recipe = "Runic Leather Headband",
				uses = { [RUGGED_LEATHER] = 686, [RUNECLOTH] = 490, [RUNE_THREAD] = 49 },
				note = "Pattern: Jase Farlane, Light's Hope Chapel (Eastern Plaguelands). Yellow from 285, green from 295, so expect a few extra. Cheaper with one of these patterns off the AH (take the first you can get at a good price): Tribal only, 49 Chimeric Vests 265-300 (490 Rugged Leather, 490 Chimera Leather) if Chimera Leather is cheaper than Rugged; 49 Tooled Leather Crowns 265-300 (686 Rugged Leather, 49 Orange Dye, no Runecloth) if the pattern costs less than 300 Runecloth; 5 headbands then 36 Tooled Leather Bracers from 270 (430 Rugged Leather, 50 Runecloth, 36 Orange Dye in all) if the pattern costs less than 230 Rugged Leather; 10 headbands then 27 Blue Suede Bracers from 275 (410 Rugged Leather, 100 Runecloth, 27 Blue Dye) if it costs less than 280 Rugged Leather. 15 headbands then 20 Blue Suede Hats from 280 (530 Rugged Leather, 150 Runecloth, 80 Blue Dye) need a Sewing Machine placed by a 300 leatherworker." },
		},
	},
	{
		key = "tailoring", name = "Tailoring", skillLine = 197, top = 300,
		-- No routes to pick: the guide's alternatives (Azure Silk Cloaks at 150, Runecloth Belts for the bags at 215,
		-- Brightcloth Cloaks at 240, Cuffs or Gloves then Shoulders for the Headbands at 250,
		-- Wizardweave Turbans at 270) are in those steps' notes.
		choices = {},
		-- Cloth drops for everyone, so every alt routes it here. Heavy and Rugged
		-- Leather come from the Skinners (the Leatherworker gets first call: guide order decides).
		mats = { LINEN, WOOL, SILK, MAGEWEAVE, RUNECLOTH, HEAVY_LEATHER, RUGGED_LEATHER, IRONWEB_SILK },
		madeFrom = {
			[BOLT_LINEN] = { LINEN, 2 }, [BOLT_WOOL] = { WOOL, 3 },
			[BOLT_SILK] = { SILK, 4 }, [BOLT_MAGEWEAVE] = { MAGEWEAVE, 5 },
			[BOLT_RUNECLOTH] = { RUNECLOTH, 5 },
		},
		ranks = ranks(
			{ Horde = "Magar (Orgrimmar), Rhiannon Davis (Undercity), Tepa (Thunder Bluff), Othesia Evengale or Taleen Shimmerthread (Zephras Isle)",
			  Alliance = "Sellandus (Stormwind), Jormund Stonebrow (Ironforge), Me'lynn (Darnassus), Othesia Evengale or Taleen Shimmerthread (Zephras Isle)" },
			{ Horde = "Josef Gregorian (Undercity)", Alliance = "Georgio Bolero (Stormwind)" },
			{ Horde = "Daryl Stack (Tarren Mill, Hillsbrad Foothills)", Alliance = "Timothy Worthington (Theramore, Dustwallow Marsh)" }),
		steps = {
			{ lo = 1,   hi = 30,  crafts = 30, recipe = "Bolt of Linen Cloth", uses = { [LINEN] = 60 }, makes = { [BOLT_LINEN] = 30 },
				note = "Keep the bolts for the belts. Thread and dye: Tailoring Supply vendor by the trainer (in Tirisfal, Abigail Shiel in Brill)." },
			{ lo = 30,  hi = 55,  crafts = 28, recipe = "Linen Belt", uses = { [BOLT_LINEN] = 28, [COARSE_THREAD] = 28 } },
			{ lo = 55,  hi = 80,  crafts = 37, recipe = "Bolt of Woolen Cloth", uses = { [WOOL] = 111 }, makes = { [BOLT_WOOL] = 37 },
				note = "Learn Journeyman first or you stop at 75. Keep the bolts for the capes and shoulders." },
			{ lo = 80,  hi = 95,  crafts = 22, recipe = "Woolen Cape", uses = { [BOLT_WOOL] = 22, [FINE_THREAD] = 22 },
				note = "If the bolts already took you past 80, make capes until 95." },
			{ lo = 95,  hi = 100, crafts = 5,  recipe = "Double-stitched Woolen Shoulders", uses = { [BOLT_WOOL] = 15, [FINE_THREAD] = 10 } },
			{ lo = 100, hi = 120, crafts = 55, recipe = "Bolt of Silk Cloth",
				uses = { [SILK] = 220 }, makes = { [BOLT_SILK] = 55 },
				note = "Keep the bolts: 203 (812 Silk) through 185, so make them all now if you like." },
			{ lo = 120, hi = 125, crafts = 5,  recipe = "Azure Silk Hood", uses = { [BOLT_SILK] = 10, [BLUE_DYE] = 10, [FINE_THREAD] = 5 } },
			{ lo = 125, hi = 140, crafts = 15, recipe = "Small Silk Pack",
				uses = { [BOLT_SILK] = 45, [HEAVY_LEATHER] = 30, [FINE_THREAD] = 45 } },
			{ lo = 140, hi = 150, crafts = 23, recipe = "Bolt of Mageweave",
				uses = { [MAGEWEAVE] = 115 }, makes = { [BOLT_MAGEWEAVE] = 23 },
				note = "Only the Expert trainers teach this one. Keep the bolts: 144 (720 Mageweave) through 225. Bolts off the AH are fine if they're cheaper than the cloth." },
			{ lo = 150, hi = 171, crafts = 21, recipe = "Crimson Silk Vest", uses = { [BOLT_SILK] = 84, [RED_DYE] = 42, [FINE_THREAD] = 42 },
				note = "Expert first, or you stop at 150. A bit cheaper if you're passing the vendor: 26 Azure Silk Cloaks instead (78 Bolts of Silk Cloth, 52 Blue Dye, 52 Fine Thread). Pattern (bind on pickup): Jun'ha (Hammerfall, Arathi Highlands) or Norvin Alderman (Dalaran, Alterac Mountains)." },
			{ lo = 171, hi = 185, crafts = 16, recipe = "Crimson Silk Pantaloons", uses = { [BOLT_SILK] = 64, [RED_DYE] = 32, [SILKEN_THREAD] = 32 } },
			{ lo = 185, hi = 200, crafts = 22, recipe = "Black Mageweave Leggings", uses = { [BOLT_MAGEWEAVE] = 44, [SILKEN_THREAD] = 66 },
				note = "Yellow the whole way, so expect a few extra crafts." },
			{ lo = 200, hi = 205, crafts = 5,  recipe = "Black Mageweave Shoulders", uses = { [BOLT_MAGEWEAVE] = 15, [HEAVY_SILKEN_THREAD] = 10 },
				note = "Only the Artisan trainers teach this one, not the Expert trainers. Alliance: Theramore sells no Rune Thread, bring it." },
			{ lo = 205, hi = 215, crafts = 23, recipe = "Bolt of Runecloth",
				uses = { [RUNECLOTH] = 115 }, makes = { [BOLT_RUNECLOTH] = 23 },
				note = "Keep the bolts: 200 (1,000 Runecloth) through 270, so make them all now if you like." },
			{ lo = 215, hi = 225, crafts = 17, recipe = "Red Mageweave Bag",
				uses = { [BOLT_MAGEWEAVE] = 85, [RED_DYE] = 34, [HEAVY_SILKEN_THREAD] = 34 },
				note = "Yellow the whole way. Don't want the bags? 10 Runecloth Belts instead (30 Bolts of Runecloth, 10 Rune Thread)." },
			{ lo = 225, hi = 240, crafts = 24, recipe = "Runecloth Belt", uses = { [BOLT_RUNECLOTH] = 72, [RUNE_THREAD] = 24 },
				note = "Artisan first." },
			{ lo = 240, hi = 250, crafts = 11, recipe = "Runecloth Gloves",
				uses = { [BOLT_RUNECLOTH] = 44, [RUGGED_LEATHER] = 44, [RUNE_THREAD] = 11 },
				note = "Pattern: Qia (Everlook bank, Winterspring). With the Brightcloth Cloak pattern, 11 cloaks work too (44 bolts, 22 Gold Bar)." },
			-- 250-270: one of three in the guide. Its shopping list is for the Runecloth Headband
			-- (pattern off the AH, usually the cheapest); the Cuffs (if you already have that
			-- pattern) and Gloves then Shoulders are in the note.
			{ lo = 250, hi = 270, crafts = 21, recipe = "Runecloth Headband",
				uses = { [BOLT_RUNECLOTH] = 84, [IRONWEB_SILK] = 42, [RUNE_THREAD] = 21 },
				note = { Horde = "Pattern: AH, don't pay more than 10g. Already have the Runecloth Cuffs pattern? 21 Cuffs instead (105 bolts, 21 Ironweb Spider Silk). No Headband pattern on the AH? Get the Cuffs pattern: Pexmit (Mount Hyjal, 10g, bind on pickup), or the quest Threading a Solution from Kal'tinzan (Elderwild, Hyjal; level 54). Or, with the Runecloth Shoulders pattern (AH): 19 Runecloth Gloves to 260 (76 bolts, 76 Rugged Leather), then 10 Shoulders to 270 (70 bolts, 20 Ironweb Spider Silk, 40 Rugged Leather); that costs more.",
					Alliance = "Pattern: AH, don't pay more than 10g. Already have the Runecloth Cuffs pattern? 21 Cuffs instead (105 bolts, 21 Ironweb Spider Silk). No Headband pattern on the AH? Get the Cuffs pattern: Pexmit (Mount Hyjal, 10g). Bind on pickup, buy it on this alt. Or, with the Runecloth Shoulders pattern (AH): 19 Runecloth Gloves to 260 (76 bolts, 76 Rugged Leather), then 10 Shoulders to 270 (70 bolts, 20 Ironweb Spider Silk, 40 Rugged Leather); that costs more." } },
			-- 270-300 depends on the pattern you can get; the guide's first pick is the Shoulders
			-- (world drop). Wizardweave Turban (rare) also reaches 300: 68 turbans, 408 bolts,
			-- 272 Dream Dust, 68 Star Ruby. The page's Cenarion Circle recipes for 285-300 need a
			-- Loom another tailor placed (a Loom takes Tailoring 300), so they are not listed.
			{ lo = 270, hi = 300, crafts = 68, recipe = "Runecloth Shoulders",
				uses = { [BOLT_RUNECLOTH] = 476, [IRONWEB_SILK] = 136, [RUGGED_LEATHER] = 272, [RUNE_THREAD] = 68 },
				note = "Pattern: world drop, check the AH. 476 more bolts (2,380 Runecloth). Green at the end, so you might need even more. No pattern? A Wizardweave Turban pattern (rare, AH) reaches 300 too: 68 turbans, 408 bolts, 272 Dream Dust, 68 Star Ruby." },
		},
	},
	{
		key = "enchanting", name = "Enchanting", skillLine = 333, top = 300,
		choices = {
			ench = { "essence", "dust", "noformula", label = "21-150" },
			vision = { "souldust", "visiondust", label = "185-200" },
			lotus = { "manaoil", "bracer", label = "250-270" },
			wizard = { "wizardoil", "shields", label = "275-295" },
		},
		-- Dusts and essences mostly come from this alt's own disenchanting;
		-- the rods come from the Blacksmith.
		mats = { STRANGE_DUST, LESSER_MAGIC, SOUL_DUST, VISION_DUST, DREAM_DUST, ILLUSION_DUST,
			GREATER_ASTRAL, GREATER_MYSTIC, LESSER_NETHER, GREATER_ETERNAL, SMALL_BRILLIANT, LARGE_BRILLIANT,
			SHADOWGEM, IRIDESCENT_PEARL, BLACK_PEARL, GOLDEN_PEARL, PURPLE_LOTUS, FIREBLOOM,
			SILVER_ROD, GOLDEN_ROD, TRUESILVER_ROD, ARCANITE_ROD },
		madeFrom = {},
		ranks = ranks(
			{ Horde = "Godan (Orgrimmar), Lavinia Crowe (Undercity), Teg Dawnstrider (Thunder Bluff)",
			  Alliance = "Lucan Cordell (Stormwind), Gimble Thistlefuzz (Ironforge), Taladan (Darnassus)" },
			{ Horde = "Hgarth (Sun Rock Retreat, Stonetalon Mountains)", Alliance = "Kitta Firewind (top of the Tower of Azora, Elwynn Forest), Vanessa Sellers (Dalaran), Melanie Sable (Riverglades)" },
			{ Horde = "Annora (Uldaman, both factions)", Alliance = "Annora (Uldaman, both factions)" }),
		steps = {
			{ lo = 1,   hi = 2,   crafts = 1,  recipe = "Runed Copper Rod", uses = { [COPPER_ROD] = 1, [MOTE_OF_MAGIC] = 1 },
				note = "Rod and Motes: Enchanting Supply vendor by the capital trainer (10c each), not the AH. Starting-zone trainers don't have one, except Zephras Isle and Brill." },
			{ lo = 2,   hi = 21,  crafts = 19, recipe = "Enchant Bracer - Inferior Stamina", uses = { [MOTE_OF_MAGIC] = 19 },
				note = "Disenchanting gives points too (every time until 20), so disenchant what you have first and make fewer of these." },
			{ lo = 21,  hi = 70,  crafts = 49, recipe = "Enchant Bracer - Minor Deflect", choice = "ench", options = { "essence", "noformula" },
				uses = { [LESSER_MAGIC] = 49 }, note = "Greater Magic Essence splits into 3 Lesser (right-click it)." },
			{ lo = 21,  hi = 70,  crafts = 49, recipe = "Enchant Chest - Inferior Stamina", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 49 } },
			{ lo = 70,  hi = 109, crafts = 49, recipe = "Enchant Chest - Minor Absorption", choice = "ench", options = { "essence", "noformula" },
				uses = { [LESSER_MAGIC] = 49 }, note = "Journeyman first." },
			{ lo = 70,  hi = 85,  crafts = 21, recipe = "Enchant Chest - Inferior Stamina", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 21 }, note = "Journeyman first." },
			{ lo = 85,  hi = 100, crafts = 15, recipe = "Enchant Bracer - Minor Stamina", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 30 } },
			{ lo = 100, hi = 109, crafts = 9,  recipe = "Enchant Cloak - Minor Protection", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 18 } },
			{ lo = 109, hi = 110, crafts = 1,  recipe = "Runed Silver Rod",
				uses = { [SILVER_ROD] = 1, [STRANGE_DUST] = 3, [LESSER_MAGIC] = 4, [SHADOWGEM] = 1 },
				note = "Silver Rod: your Blacksmith makes it (Silver Bar + 2 Rough Grinding Stone), or the AH." },
			{ lo = 110, hi = 125, crafts = 23, recipe = "Greater Magic Wand", choice = "ench", options = { "essence", "noformula" },
				uses = { [LESSER_MAGIC] = 46, [SIMPLE_WOOD] = 23 }, note = "Simple Wood is vendor-bought." },
			{ lo = 125, hi = 150, crafts = 37, recipe = "Enchant 2H Weapon - Lesser Intellect", choice = "ench", option = "essence",
				uses = { [LESSER_MAGIC] = 148 },
				note = "Formula: Kithas (Orgrimmar), Nata Dawnstrider (Thunder Bluff), Leo Sarn (Silverpine), Tilli Thistlefuzz (Ironforge). Buy Minor Mana Oil and Lesser Wizard Oil there too, for 150 and 200." },
			{ lo = 125, hi = 150, crafts = 25, recipe = "Enchant Boots - Minor Stamina", choice = "ench", option = "noformula",
				uses = { [STRANGE_DUST] = 100 }, note = "The guide's route for when you skip the Lesser Intellect formula." },
			{ lo = 110, hi = 130, crafts = 29, recipe = "Enchant Cloak - Minor Protection", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 58 }, note = "Yellow the whole way. Not at 130 after these? Start the boots." },
			{ lo = 130, hi = 150, crafts = 20, recipe = "Enchant Boots - Minor Stamina", choice = "ench", option = "dust",
				uses = { [STRANGE_DUST] = 80 },
				note = "If 20 Soul Dust costs less than 80 Strange Dust, make Enchant Bracer - Lesser Stamina instead." },
			{ lo = 150, hi = 151, crafts = 1,  recipe = "Runed Golden Rod",
				uses = { [GOLDEN_ROD] = 1, [IRIDESCENT_PEARL] = 1, [GREATER_ASTRAL] = 1, [SOUL_DUST] = 1 }, note = "Expert first." },
			{ lo = 151, hi = 165, crafts = 16, recipe = "Minor Mana Oil",
				uses = { [SOUL_DUST] = 16, [MAPLE_SEED] = 32, [LEADED_VIAL] = 16 },
				note = "Formula: Kithas, Nata Dawnstrider, Thaddeus Webb (Undercity), Vaean (Darnassus), Tilli Thistlefuzz, Jessara Cordell (Stormwind). Maple Seed: Reagent vendor. Leaded Vial: Alchemy Supply." },
			{ lo = 165, hi = 185, crafts = 22, recipe = "Enchant Boots - Lesser Agility", uses = { [SOUL_DUST] = 22 } },
			{ lo = 185, hi = 200, crafts = 22, recipe = "Enchant Boots - Lesser Agility", choice = "vision", option = "souldust",
				uses = { [SOUL_DUST] = 22 }, note = "Yellow from 180, so expect a few extra. Switch to Bracer - Strength if 2 Vision Dust costs less than 3 Soul Dust." },
			{ lo = 185, hi = 200, crafts = 15, recipe = "Enchant Bracer - Strength", choice = "vision", option = "visiondust",
				uses = { [VISION_DUST] = 15 } },
			{ lo = 200, hi = 201, crafts = 1,  recipe = "Runed Truesilver Rod",
				uses = { [TRUESILVER_ROD] = 1, [BLACK_PEARL] = 1, [GREATER_MYSTIC] = 1, [VISION_DUST] = 1 } },
			{ lo = 201, hi = 220, crafts = 25, recipe = "Lesser Wizard Oil",
				uses = { [VISION_DUST] = 25, [STRANGLETHORN_SEED] = 50, [LEADED_VIAL] = 25 },
				note = "Stranglethorn Seed: Reagent vendor. Leaded Vial: Alchemy Supply." },
			{ lo = 220, hi = 225, crafts = 5,  recipe = "Enchant Cloak - Greater Defense", uses = { [VISION_DUST] = 5 } },
			{ lo = 225, hi = 250, crafts = 37, recipe = "Enchant Gloves - Agility", uses = { [VISION_DUST] = 37 },
				note = "Artisan: Annora in Uldaman (back entrance), she spawns once her room is cleared. Learn everything she teaches while you're there (about 12g), and bring about 50 Vision Dust to reach 250. Yellow from 230." },
			{ lo = 250, hi = 270, crafts = 26, recipe = "Lesser Mana Oil", choice = "lotus", option = "manaoil",
				uses = { [DREAM_DUST] = 26, [PURPLE_LOTUS] = 26, [CRYSTAL_VIAL] = 26 },
				note = "Formula: Kania, upstairs at the Silithus inn; buy Formula: Wizard Oil from her too, for 275. Crystal Vial: Mishta there, or any Alchemy Supply vendor." },
			{ lo = 250, hi = 270, crafts = 23, recipe = "Enchant Bracer - Greater Strength", choice = "lotus", option = "bracer",
				uses = { [DREAM_DUST] = 23, [LESSER_NETHER] = 46 }, note = "Taught by Annora. For when there's no Purple Lotus." },
			{ lo = 270, hi = 275, crafts = 5,  recipe = "Enchant Shield - Greater Stamina", uses = { [DREAM_DUST] = 30 },
				note = "Formula: Daniel Bartlett (Undercity), Mythrin'dir (Darnassus). Bind on pickup, buy it on this alt. You make these again at 295." },
			{ lo = 275, hi = 295, crafts = 26, recipe = "Wizard Oil", choice = "wizard", option = "wizardoil",
				uses = { [ILLUSION_DUST] = 78, [FIREBLOOM] = 52, [CRYSTAL_VIAL] = 26 },
				note = "Formula: Kania (Silithus). From 290 you can make the Runed Arcanite Rod (last step)." },
			{ lo = 275, hi = 295, crafts = 23, recipe = "Enchant Shield - Greater Stamina", choice = "wizard", option = "shields",
				uses = { [DREAM_DUST] = 138 }, note = "For when Illusion Dust is dear." },
			{ lo = 295, hi = 299, crafts = 8,  recipe = "Enchant Shield - Greater Stamina", uses = { [DREAM_DUST] = 48 },
				note = "If Wizard Oil sells well, about 15 more oils work instead." },
			{ lo = 299, hi = 300, crafts = 1,  recipe = "Runed Arcanite Rod",
				uses = { [ARCANITE_ROD] = 1, [GOLDEN_PEARL] = 1, [ILLUSION_DUST] = 10, [GREATER_ETERNAL] = 4, [SMALL_BRILLIANT] = 4, [LARGE_BRILLIANT] = 2 },
				note = "Formula: Lorelae Wintersong, Nighthaven (Moonglade). You can make it from 290; one more shield gives the last point if you'd rather wait." },
		},
	},
	{
		key = "blacksmithing", name = "Blacksmithing", skillLine = 164, top = 300,
		choices = {
			spurs = { "heavymithril", "spurs", label = "210-245" },
			plans = { "imperial", "rapier", "hammer", "thoriumbracers", "thoriumbelt", label = "245-270" },
			finish = { "imperial", "radiant", "thorium", label = "270-300" },
		},
		-- Ore, stone and gems come from the Miner, leather from the Skinners, the
		-- Mageweave for the coifs from anyone (the Tailor gets first call).
		-- Shadowgems and Black Pearls are for the Big Black Maces (the Enchanter
		-- gets first call on the one of each the rods take).
		-- Bars are smelted from ore (or bought), so shortfalls show as ore.
		mats = { ROUGH_STONE, COARSE_STONE, HEAVY_STONE, SOLID_STONE, DENSE_STONE,
			COPPER_ORE, TIN_ORE, SILVER_ORE, IRON_ORE, MITHRIL_ORE, THORIUM_ORE, TRUESILVER_ORE,
			HEAVY_LEATHER, THICK_LEATHER, RUGGED_LEATHER, MAGEWEAVE,
			CITRINE, STAR_RUBY, AQUAMARINE, SHADOWGEM, BLACK_PEARL },
		madeFrom = {
			[ROUGH_GS] = { ROUGH_STONE, 2 }, [COARSE_GS] = { COARSE_STONE, 2 },
			[HEAVY_GS] = { HEAVY_STONE, 3 }, [SOLID_GS] = { SOLID_STONE, 4 }, [DENSE_GS] = { DENSE_STONE, 4 },
			[COPPER_BAR] = { COPPER_ORE, 1 }, [SILVER_BAR] = { SILVER_ORE, 1 },
			[IRON_BAR] = { IRON_ORE, 1 }, [MITHRIL_BAR] = { MITHRIL_ORE, 1 },
			[THORIUM_BAR] = { THORIUM_ORE, 1 }, [TRUESILVER_BAR] = { TRUESILVER_ORE, 1 },
			[BRONZE_BAR] = { { COPPER_ORE, 0.5 }, { TIN_ORE, 0.5 } }, -- 1 Copper + 1 Tin = 2 Bronze
			[STEEL_BAR] = { { IRON_ORE, 1 }, { COAL, 1 } },
		},
		ranks = ranks(
			{ Horde = "Snarl (Orgrimmar), James Van Brunt (Undercity), Karn Stonehoof (Thunder Bluff), Angus Hammerhand (Bandarion Keep, Tirisfal), Daeann Steelwind (Valanaar, Zephras Isle)",
			  Alliance = "Therum Deepforge (Stormwind), Rotgath Stonebeard (Ironforge), Daeann Steelwind (Valanaar, Zephras Isle)" },
			{ Horde = "Saru Steelfury (Orgrimmar)", Alliance = "Bengus Deepforge (Ironforge)" },
			{ Horde = "Brikk Keencraft (Booty Bay, both factions)", Alliance = "Brikk Keencraft (Booty Bay, both factions)" }),
		steps = {
			{ lo = 1,   hi = 25,  crafts = 30, recipe = "Rough Sharpening Stone", uses = { [ROUGH_STONE] = 30 },
				note = "Buy a Blacksmith Hammer from the vendor by the trainer, most recipes need it." },
			{ lo = 25,  hi = 75,  crafts = 84, recipe = "Rough Grinding Stone", uses = { [ROUGH_STONE] = 168 },
				note = "Journeyman at 75. Your Enchanter's Silver Rod takes 2 of these and a Silver Bar." },
			{ lo = 75,  hi = 84,  crafts = 60, recipe = "Coarse Grinding Stone", uses = { [COARSE_STONE] = 120 }, makes = { [COARSE_GS] = 60 },
				note = "Make all 60: 10 for the bracers at 95, 22 at 115, 20 for the boots at 126, 8 for the gauntlets at 136. Green, so if you're not at 84 after them, start the leggings." },
			{ lo = 84,  hi = 95,  crafts = 11, recipe = "Rough Bronze Leggings", uses = { [BRONZE_BAR] = 66 } },
			{ lo = 95,  hi = 100, crafts = 5,  recipe = "Patterned Bronze Bracers", uses = { [BRONZE_BAR] = 25, [COARSE_GS] = 10 } },
			{ lo = 100, hi = 115, crafts = 30, recipe = "Heavy Grinding Stone", uses = { [HEAVY_STONE] = 90 }, makes = { [HEAVY_GS] = 30 },
				note = "Keep all 30 for the Golden Scale Bracers at 185." },
			{ lo = 115, hi = 126, crafts = 11, recipe = "Patterned Bronze Bracers", uses = { [BRONZE_BAR] = 55, [COARSE_GS] = 22 } },
			{ lo = 126, hi = 136, crafts = 10, recipe = "Silvered Bronze Boots",
				uses = { [BRONZE_BAR] = 60, [SILVER_BAR] = 10, [COARSE_GS] = 20 } },
			{ lo = 136, hi = 140, crafts = 4,  recipe = "Silvered Bronze Gauntlets",
				uses = { [BRONZE_BAR] = 32, [SILVER_BAR] = 4, [COARSE_GS] = 8 }, note = "Uses the last 8 Coarse Grinding Stones." },
			{ lo = 140, hi = 175, crafts = 40, recipe = "Green Iron Bracers", uses = { [IRON_BAR] = 240, [GREEN_DYE] = 40 },
				note = "Only the Expert trainers teach this one. Learn Expert there too, or you stop at 150. Green Dye: Tamar (Orgrimmar) or Bombus Finespindle (Ironforge)." },
			{ lo = 175, hi = 180, crafts = 8,  recipe = "Solid Grinding Stone", uses = { [SOLID_STONE] = 32 }, makes = { [SOLID_GS] = 8 },
				note = "Keep all 8 for 210. Have the Mithril Spurs plans? Make all 129 the spurs take now (516 Solid Stone): they reach 185, so skip the sharpening stones." },
			{ lo = 180, hi = 185, crafts = 28, recipe = "Solid Sharpening Stone", uses = { [SOLID_STONE] = 28 },
				note = "Green, so expect a few extra." },
			{ lo = 185, hi = 195, crafts = 15, recipe = "Golden Scale Bracers", uses = { [STEEL_BAR] = 75, [HEAVY_GS] = 30 },
				note = "Steel: smelt Iron Bar + Coal yourself at Mining 165. Coal: Blacksmithing Supply vendor. Alliance: keep 6 in case you go Armorsmith." },
			{ lo = 195, hi = 210, crafts = 17, recipe = "Mithril Plate Pants", uses = { [MITHRIL_BAR] = 204 } },
			-- 210-245: two tabs in the guide. The Mithril Spurs plans are a world drop (AH) and
			-- save about 130 Thorium Bar and 150 Mithril Bar; without them it is the Heavy Mithril tab.
			{ lo = 210, hi = 215, crafts = 6,  recipe = "Heavy Mithril Axe", choice = "spurs", option = "heavymithril",
				uses = { [MITHRIL_BAR] = 72, [CITRINE] = 12, [SOLID_GS] = 6, [HEAVY_LEATHER] = 24 },
				note = "Keep 2 in case you go Weaponsmith." },
			{ lo = 215, hi = 225, crafts = 10, recipe = "Mithril Coif", choice = "spurs", option = "heavymithril",
				uses = { [MITHRIL_BAR] = 100, [MAGEWEAVE] = 60 },
				note = "Artisan: Brikk Keencraft, Booty Bay; only he teaches this one. Keep 2 in case you go Armorsmith." },
			{ lo = 210, hi = 225, crafts = 15, recipe = "Mithril Spurs", choice = "spurs", option = "spurs",
				uses = { [MITHRIL_BAR] = 60, [SOLID_GS] = 45 },
				note = "Plans: Mithril Spurs is a world drop, check the AH; you can learn it at 210. Going Weaponsmith? Make 2 Heavy Mithril Axes too." },
			{ lo = 225, hi = 235, crafts = 16, recipe = "Dense Sharpening Stone", uses = { [DENSE_STONE] = 16 },
				note = "Artisan first: Brikk Keencraft, Booty Bay; only he teaches this one." },
			{ lo = 235, hi = 240, crafts = 9,  recipe = "Big Black Mace", choice = "spurs", option = "heavymithril",
				uses = { [MITHRIL_BAR] = 144, [BLACK_PEARL] = 9, [SHADOWGEM] = 36, [SOLID_GS] = 9, [THICK_LEATHER] = 18 },
				note = "Black Pearls or Shadowgems dear? 11 Heavy Mithril Boots instead (154 Mithril Bar, 44 Thick Leather); the maces vendor for a lot more. Going Armorsmith? Make 2 Heavy Mithril Boots too." },
			{ lo = 235, hi = 245, crafts = 28, recipe = "Mithril Spurs", choice = "spurs", option = "spurs",
				uses = { [MITHRIL_BAR] = 112, [SOLID_GS] = 84 },
				note = "The next plans come from Derotain Mudsipper in Gadgetzan (20 Thorium Bar), or use a world-drop plan from 245." },
			-- The Imperial Plate plans come from Derotain Mudsipper's quests in Gadgetzan (level 50;
			-- do his A Blue Light Bargain first). Each costs Thorium Bars on top of the crafts below:
			-- belt 20, bracers 20, boots and leggings 100 together.
			{ lo = 240, hi = 245, crafts = 5,  recipe = "Imperial Plate Belt", choice = "spurs", option = "heavymithril",
				uses = { [THORIUM_BAR] = 110, [RUGGED_LEATHER] = 30, [AQUAMARINE] = 5 },
				note = "Plans: Derotain Mudsipper (Gadgetzan) quest, 20 Thorium Bar; bring 40 to get the bracers plans too. Have a world-drop plan for 245-255 (/mb path plans)? Skip the belts and make 5 more of that instead (6 more rapiers)." },
			-- 245-270: two tabs in the guide. A world-drop plan (AH) is usually the cheapest way to
			-- 255; without one it is Imperial Plate Bracers all the way. The rapier and the hammer
			-- are the cheapest, the Thorium Belt saves the least.
			{ lo = 245, hi = 270, crafts = 27, recipe = "Imperial Plate Bracers", choice = "plans", option = "imperial",
				uses = { [THORIUM_BAR] = 540, [STAR_RUBY] = 27 },
				note = "Plans: Derotain Mudsipper's Imperial Plate Bracer quest (level 50), 20 Thorium Bar. With the Officer's Gloves plans (dungeon drop, bind on pickup), those are cheaper from 250 to 255." },
			{ lo = 245, hi = 255, crafts = 21, recipe = "Dazzling Mithril Rapier", choice = "plans", option = "rapier",
				uses = { [MITHRIL_BAR] = 294, [AQUAMARINE] = 21, [LESSER_MOONSTONE] = 42, [MOSS_AGATE] = 42, [SOLID_GS] = 21, [MAGEWEAVE] = 42 },
				note = "Plans: world drop, check the AH." },
			{ lo = 245, hi = 255, crafts = 15, recipe = "Runed Mithril Hammer", choice = "plans", option = "hammer",
				uses = { [MITHRIL_BAR] = 270, [CORE_OF_EARTH] = 30, [SOLID_GS] = 15, [THICK_LEATHER] = 60 },
				note = "Plans: world drop, check the AH." },
			{ lo = 245, hi = 255, crafts = 12, recipe = "Thorium Bracers", choice = "plans", option = "thoriumbracers",
				uses = { [THORIUM_BAR] = 144, [BLUE_POWER_CRYSTAL] = 48 }, note = "Plans: world drop, check the AH." },
			{ lo = 245, hi = 255, crafts = 16, recipe = "Thorium Belt", choice = "plans", option = "thoriumbelt",
				uses = { [THORIUM_BAR] = 192, [RED_POWER_CRYSTAL] = 64 }, note = "Plans: world drop, check the AH. Saves the least of the four." },
			{ lo = 255, hi = 270, crafts = 17, recipe = "Imperial Plate Bracers", choice = "plans",
				options = { "rapier", "hammer", "thoriumbracers", "thoriumbelt" },
				uses = { [THORIUM_BAR] = 340, [STAR_RUBY] = 17 },
				note = "Plans: Derotain Mudsipper's Imperial Plate Bracer quest (level 50), 20 Thorium Bar; do his A Blue Light Bargain first. Below 50? A world-drop plan off the AH costs about the same: 15 Thorium Boots (300 Thorium Bar, 120 Rugged Leather, 60 Green Power Crystal) or 15 Thorium Helms (360 Thorium Bar, 15 Star Ruby, 60 Yellow Power Crystal)." },
			-- 270-300: three ways in the guide. Thorium Leggings (world-drop plans) are usually the
			-- cheapest, then Radiant (two world-drop plans); Imperial Plate needs no AH plans.
			{ lo = 270, hi = 290, crafts = 20, recipe = "Imperial Plate Boots", choice = "finish", option = "imperial",
				uses = { [THORIUM_BAR] = 680, [STAR_RUBY] = 20, [AQUAMARINE] = 20 },
				note = "Plans: Derotain quest. The boots and leggings quests take 100 Thorium Bar together." },
			{ lo = 290, hi = 300, crafts = 10, recipe = "Imperial Plate Leggings", choice = "finish", option = "imperial",
				uses = { [THORIUM_BAR] = 440, [STAR_RUBY] = 20 }, note = "Plans: Derotain quest." },
			{ lo = 270, hi = 290, crafts = 22, recipe = "Radiant Boots", choice = "finish", option = "radiant",
				uses = { [THORIUM_BAR] = 308, [HEART_OF_FIRE] = 88 }, note = "Plans: world drop, check the AH (you need the Radiant Leggings plans too)." },
			{ lo = 290, hi = 300, crafts = 10, recipe = "Radiant Leggings", choice = "finish", option = "radiant",
				uses = { [THORIUM_BAR] = 200, [HEART_OF_FIRE] = 40 }, note = "Plans: world drop, check the AH." },
			{ lo = 270, hi = 275, crafts = 11, recipe = "Imperial Plate Bracers", choice = "finish", option = "thorium",
				uses = { [THORIUM_BAR] = 220, [STAR_RUBY] = 11 }, note = "Thorium Leggings are learned at 275, so stop there: most need 8 or fewer, 11 at most." },
			{ lo = 275, hi = 300, crafts = 27, recipe = "Thorium Leggings", choice = "finish", option = "thorium",
				uses = { [THORIUM_BAR] = 702, [RED_POWER_CRYSTAL] = 108 }, note = "Plans: world drop, check the AH. Usually the cheapest way to 300." },
		},
	},
	{
		key = "mining", name = "Mining", skillLine = 186, top = 300, window = "Smelting",
		choices = {},
		-- Nothing is routed to the Miner; the ore goes to the Blacksmith.
		-- These steps are where to mine and what to smelt for points.
		mats = {},
		madeFrom = {},
		ranks = ranks(
			{ Horde = "Makaru (Orgrimmar), Brom Killian (Undercity), Brek Stonehoof (Thunder Bluff)",
			  Alliance = "Gelman Stonehand (Stormwind), Geofram Bouldertoe (Ironforge), Kurdram Stonehammer (Auberdine)" },
			{ Horde = "Makaru (Orgrimmar), Brom Killian (Undercity), Brek Stonehoof (Thunder Bluff)",
			  Alliance = "Gelman Stonehand (Stormwind), Geofram Bouldertoe (Ironforge), Kurdram Stonehammer (Auberdine)" },
			{ Horde = "Makaru (Orgrimmar), Brom Killian (Undercity), Brek Stonehoof (Thunder Bluff)",
			  Alliance = "Gelman Stonehand (Stormwind), Geofram Bouldertoe (Ironforge), Kurdram Stonehammer (Auberdine)" }),
		steps = {
			{ lo = 1,   hi = 65,  recipe = "Mine Copper Ore",
				zones = { Horde = "Durotar (best), Mulgore, Tirisfal Glades, Zephras Isle",
					Alliance = "Elwynn Forest (best), Dun Morogh, Teldrassil, Zephras Isle" },
				note = "Smelt as you go at the forge in Razor Hill, Brill, Goldshire or Kharanos. Keep 70 Copper Bars for Bronze. Starting-zone trainers only teach to 75." },
			{ lo = 65,  hi = 75,  crafts = 70, recipe = "Smelt Tin", uses = { [TIN_ORE] = 70 }, makes = { [TIN_BAR] = 70 },
				note = "Learn Smelt Tin and Smelt Bronze at 65. Tin goes grey at 75." },
			{ lo = 75,  hi = 105, crafts = 70, recipe = "Smelt Bronze", uses = { [COPPER_BAR] = 70, [TIN_BAR] = 70 }, makes = { [BRONZE_BAR] = 140 },
				note = "2 bars a smelt. It may take a few more than 70 to reach 105." },
			{ lo = 105, hi = 125, recipe = "Mine Tin and Silver",
				zones = { Horde = "Silverpine Forest cave, Hillsbrad Foothills, the Barrens, Ashenvale, Stonetalon Mountains",
					Alliance = "Wetlands (best), Westfall, Hillsbrad Foothills, the Barrens, Ashenvale, Stonetalon Mountains" },
				note = "Smelt Silver (105) is optional: 43 smelts to 120, it rarely gives a point after that. Ashenvale sometimes spawns Iron you can't mine until 125." },
			{ lo = 125, hi = 155, recipe = "Mine Iron",
				zones = { Horde = "Thousand Needles (safest around level 30), Riverglades (higher, or mounted: full of Iron), Arathi Highlands, Desolace",
					Alliance = "Thousand Needles (safest around level 30), Riverglades (higher, or mounted: full of Iron), Arathi Highlands, Desolace" },
				note = "Smelting about 20 Iron Ore first gets you to around 138. Nothing you can smelt gives points from 140 to 155, so mine." },
			{ lo = 155, hi = 175, crafts = 25, recipe = "Smelt Gold", uses = { [GOLD_ORE] = 25 }, makes = { [GOLD_BAR] = 25 },
				note = "Learn Smelt Gold at 155. A point every smelt to 170; 25 ore gets you to around 177. No gold? Keep mining Iron and Gold in the same zones." },
			{ lo = 175, hi = 245, recipe = "Mine Mithril (Truesilver from 230)",
				zones = { Horde = "The Hinterlands, Tanaris", Alliance = "The Hinterlands, Tanaris" },
				note = "Train Artisan at 200, before you cap at 225." },
			{ lo = 245, hi = 275, recipe = "Mine Mithril, Truesilver and Small Thorium",
				zones = { Horde = "Un'Goro Crater, Blasted Lands, Felwood", Alliance = "Un'Goro Crater, Felwood, Blasted Lands (not inside the Garrison Armory)" } },
			{ lo = 275, hi = 300, recipe = "Mine Thorium and Rich Thorium",
				zones = { Horde = "Un'Goro Crater, Eastern Plaguelands, Winterspring, Darkwhisper Gorge (Winterspring, elites), Burning Steppes",
					Alliance = "Un'Goro Crater, Eastern Plaguelands, Winterspring, Darkwhisper Gorge (Winterspring, elites), Burning Steppes" } },
		},
	},
}

-- Panel-only guides ------------------------------------------------------
-- Cooking, First Aid and Fishing (added 2026-11-20 from the Forever pages). They
-- show on the guide panel when their window is open, but nothing here is routed
-- between alts: the cloth and herbs keep going where the guides above send
-- them. First Aid in Forever also makes healing potions.

-- Cooking mats
local RAW_SMALLFISH, RAW_MACKEREL, WOLF_MEAT, BOAR_MEAT = 6291, 6303, 2672, 769
local RAW_MUD_SNAPPER, RAW_ALBACORE, BEAR_MEAT, STRIDER_MEAT, RED_APPLE = 6289, 6361, 3173, 5469, 4536
local RAW_CATFISH, TANGY_CLAM, RAPTOR_EGG = 6308, 5504, 3685
local RAPTOR_FLESH, RAW_MITHRIL_TROUT, TURTLE_MEAT = 12184, 8365, 3712
local RAW_YELLOWTAIL, RAW_REDGILL, RAW_NIGHTFIN, SPRING_WATER = 4603, 13758, 13759, 159
local MILD_SPICES, HOT_SPICES, SOOTHING_SPICES = 2678, 2692, 3713
-- First Aid mats
local SPIDER_ICHOR, BRUISEWEED, GOLDEN_SANSAM, DALARAN_NOIR = 3174, 2453, 13464, 2723

local SPICES = "Spices come from Cooking Supply vendors, don't buy them on the AH."

ns.PANEL_GUIDES = {
	{
		key = "cooking", name = "Cooking", skillLine = 185, top = 300,
		choices = {
			cook1   = { "smallfish", "mackerel", "wolf", "boar", label = "1-50" },
			cook50  = { "snapper", "albacore", "bear", "strider", label = "50-100" },
			cook130 = { "catfish", "clams", "omelet", label = "130-150" },
			cook150 = { "clams", "omelet", label = "150-175" },
			cook175 = { "raptor", "trout", "bisque", label = "175-225" },
			cook225 = { "yellowtail", "redgill", label = "225-285" },
		},
		mats = {},
		madeFrom = {},
		ranks = {
			{ name = "Journeyman", skill = 50, max = 150, trainers = {
				Horde = "Any Cooking trainer: Zamja (Orgrimmar), Eunice Burch (Undercity), Aska Mistrunner (Thunder Bluff)",
				Alliance = "Any Cooking trainer: Stephen Ryback (Stormwind), Daryl Riknussun (Ironforge), Alegorn (Darnassus)" } },
			{ name = "Expert", skill = 125, max = 225, trainers = {
				Horde = "Buy the Expert Cookbook from Wulan (Shadowprey Village, Desolace)",
				Alliance = "Buy the Expert Cookbook from Shandrina (Mystral Lake, Ashenvale)" } },
			{ name = "Artisan", skill = 225, level = 35, max = 300, trainers = {
				Horde = "Quest Clamlette Surprise, Dirge Quikcleave (Gadgetzan). Bring 12 Giant Egg, 10 Zesty Clam Meat and 20 Alterac Swiss (Innkeeper Abeqwa, Freewind Post). Buy the Spotted Yellowtail and Nightfin Soup recipes from Gikkix (Steamwheedle Port) while you're in Tanaris.",
				Alliance = "Quest Clamlette Surprise, Dirge Quikcleave (Gadgetzan). Bring 12 Giant Egg, 10 Zesty Clam Meat and 20 Alterac Swiss (Ben Trias, Stormwind, or Dwane Wertle, Dustwallow Marsh). Buy the Spotted Yellowtail and Nightfin Soup recipes from Gikkix (Steamwheedle Port) while you're in Tanaris." } },
		},
		steps = {
			{ lo = 1,   hi = 50,  crafts = 55, recipe = "Brilliant Smallfish", choice = "cook1", option = "smallfish",
				uses = { [RAW_SMALLFISH] = 55 },
				note = { Horde = "Recipe: Harn Longcast (Mulgore), Sewa Mistrunner (Thunder Bluff), Martine Tramblay (Tirisfal), Lizbeth Cromwell (Undercity).",
					Alliance = "Recipe: Tharynn Bouden (Elwynn), Gretta Ganter (Dun Morogh), Khara Deepwater (Loch Modan), Catherine Leland (Stormwind), Nyoma (Teldrassil)." } },
			{ lo = 1,   hi = 50,  crafts = 55, recipe = "Slitherskin Mackerel", choice = "cook1", option = "mackerel",
				uses = { [RAW_MACKEREL] = 55 },
				note = { Horde = "Recipe: Zansoa (Durotar), Martine Tramblay (Tirisfal).",
					Alliance = "Recipe: Tansy Puddlefizz (Ironforge), Nessa Shadowsong (Teldrassil), Kriggon Talsone (Westfall)." } },
			{ lo = 1,   hi = 50,  crafts = 55, recipe = "Charred Wolf Meat", choice = "cook1", option = "wolf",
				uses = { [WOLF_MEAT] = 55 }, note = "Taught by the trainer." },
			{ lo = 1,   hi = 50,  crafts = 55, recipe = "Roasted Boar Meat", choice = "cook1", option = "boar",
				uses = { [BOAR_MEAT] = 55 }, note = "Taught by the trainer." },

			{ lo = 50,  hi = 100, crafts = 55, recipe = "Longjaw Mud Snapper", choice = "cook50", option = "snapper",
				uses = { [RAW_MUD_SNAPPER] = 55 },
				note = { Horde = "Train Journeyman first or you stop at 75. Recipe: Harn Longcast (Mulgore), Killian Sanatha (Silverpine), Naal Mistrunner (Thunder Bluff), Lizbeth Cromwell (Undercity).",
					Alliance = "Train Journeyman first or you stop at 75. Recipe: Tharynn Bouden (Elwynn), Tansy Puddlefizz (Ironforge), Khara Deepwater (Loch Modan), Nyoma (Teldrassil)." } },
			{ lo = 50,  hi = 100, crafts = 55, recipe = "Rainbow Fin Albacore", choice = "cook50", option = "albacore",
				uses = { [RAW_ALBACORE] = 55 },
				note = { Horde = "Train Journeyman first or you stop at 75. Recipe: Zansoa (Durotar), Shankys (Orgrimmar), Killian Sanatha (Silverpine), Ronald Burch (Undercity), Kilxx (the Barrens).",
					Alliance = "Train Journeyman first or you stop at 75. Recipe: Heldan Galesong (Darkshore), Catherine Leland (Stormwind), Nessa Shadowsong (Teldrassil), Kriggon Talsone (Westfall), Stuart Fleming (Wetlands)." } },
			{ lo = 50,  hi = 100, crafts = 70, recipe = "Smoked Bear Meat", choice = "cook50", option = "bear",
				uses = { [BEAR_MEAT] = 70 },
				note = { Horde = "Turns yellow early, so 65-75 crafts. Recipe: Andrew Hilbert (Silverpine).",
					Alliance = "Turns yellow early, so 65-75 crafts. Recipe: Drac Roughcut (Loch Modan)." } },
			{ lo = 50,  hi = 100, crafts = 55, recipe = "Strider Stew", choice = "cook50", option = "strider",
				uses = { [STRIDER_MEAT] = 55, [RED_APPLE] = 55 },
				note = { Horde = "Apples are vendor-bought. Recipe: Tari'qa (the Barrens).",
					Alliance = "Apples are vendor-bought. Recipe: quest Easy Strider Living (Darkshore)." } },

			{ lo = 100, hi = 130, crafts = 30, recipe = "Bristle Whisker Catfish", uses = { [RAW_CATFISH] = 30 },
				note = { Horde = "Recipe: Derak Nightfall (Hillsbrad), Naal or Sewa Mistrunner (Thunder Bluff), Ronald Burch (Undercity), Kilxx (the Barrens).",
					Alliance = "Recipe: Lindea Rabonne (Hillsbrad), Catherine Leland (Stormwind). Or 35 Cooked Crab Claw (Kendor Kabonka, Stormwind)." } },
			{ lo = 130, hi = 150, crafts = 23, recipe = "Bristle Whisker Catfish", choice = "cook130", option = "catfish",
				uses = { [RAW_CATFISH] = 23 }, note = "The guide's route: 53 catfish in all from 100 to 150." },
			{ lo = 130, hi = 150, crafts = 25, recipe = "Goblin Deviled Clams", choice = "cook130", option = "clams",
				uses = { [TANGY_CLAM] = 25, [HOT_SPICES] = 25 }, note = "Taught by the trainer. " .. SPICES },
			{ lo = 130, hi = 150, crafts = 20, recipe = "Curiously Tasty Omelet", choice = "cook130", option = "omelet",
				uses = { [RAPTOR_EGG] = 20, [HOT_SPICES] = 20 },
				note = { Horde = "Recipe: Keena (Arathi Highlands). " .. SPICES, Alliance = "Recipe: Kendor Kabonka (Stormwind). " .. SPICES } },

			{ lo = 150, hi = 175, crafts = 28, recipe = "Goblin Deviled Clams", choice = "cook150", option = "clams",
				uses = { [TANGY_CLAM] = 28, [HOT_SPICES] = 28 }, note = "Taught by the trainer. You need the Expert Cookbook to pass 150." },
			{ lo = 150, hi = 175, crafts = 30, recipe = "Curiously Tasty Omelet", choice = "cook150", option = "omelet",
				uses = { [RAPTOR_EGG] = 30, [HOT_SPICES] = 30 },
				note = { Horde = "Recipe: Keena (Arathi Highlands). You need the Expert Cookbook to pass 150.",
					Alliance = "Recipe: Kendor Kabonka (Stormwind). You need the Expert Cookbook to pass 150." } },

			{ lo = 175, hi = 225, crafts = 55, recipe = "Roast Raptor", choice = "cook175", option = "raptor",
				uses = { [RAPTOR_FLESH] = 55, [HOT_SPICES] = 55 },
				note = { Horde = "Usually the cheapest. Recipe (bind on pickup): Keena (Arathi Highlands), Ogg'marr (Dustwallow Marsh), Nerrist (Stranglethorn).",
					Alliance = "Usually the cheapest. Recipe (bind on pickup): Hammon Karwn (Arathi Highlands), Helenia Olden (Dustwallow Marsh)." } },
			{ lo = 175, hi = 225, crafts = 55, recipe = "Mithril Headed Trout", choice = "cook175", option = "trout",
				uses = { [RAW_MITHRIL_TROUT] = 55 },
				note = { Horde = "Recipe: Wik'Tar (Ashenvale), Shankys (Orgrimmar), Kelsey Yance (Stranglethorn), Lizbeth Cromwell (Undercity), Wulan (Desolace).",
					Alliance = "Recipe: Tansy Puddlefizz (Ironforge), Stuart Fleming (Wetlands), Heldan Galesong (Darkshore), Lindea Rabonne (Hillsbrad), Kelsey Yance (Stranglethorn)." } },
			{ lo = 175, hi = 225, crafts = 55, recipe = "Soothing Turtle Bisque", choice = "cook175", option = "bisque",
				uses = { [TURTLE_MEAT] = 55, [SOOTHING_SPICES] = 55 },
				note = { Horde = "Recipe: Hillsbrad quest from Christoph Jeffcoat (Tarren Mill).", Alliance = "Recipe: Hillsbrad quest from Chef Jessen (Southshore)." } },

			{ lo = 225, hi = 285, crafts = 72, recipe = "Spotted Yellowtail", choice = "cook225", option = "yellowtail",
				uses = { [RAW_YELLOWTAIL] = 72 }, note = "Recipe: Gikkix (Steamwheedle Port, Tanaris). Buy whichever fish is cheaper." },
			{ lo = 225, hi = 285, crafts = 72, recipe = "Filet of Redgill", choice = "cook225", option = "redgill",
				uses = { [RAW_REDGILL] = 72 }, note = "Recipe: Kelsey Yance (Booty Bay). Buy whichever fish is cheaper." },
			{ lo = 285, hi = 300, crafts = 18, recipe = "Nightfin Soup", uses = { [RAW_NIGHTFIN] = 18, [SPRING_WATER] = 18 },
				note = "Recipe: Gikkix (Steamwheedle Port, Tanaris). Water is vendor-bought. Fished your own Raw Redgill? About 69 more Filet of Redgill work instead of the soup." },
		},
	},
	{
		key = "firstaid", name = "First Aid", skillLine = 129, top = 300,
		choices = {
			aid1  = { "bandages", "potions", label = "1-75" },
			aid90 = { "bandages", "potions", label = "90-150" },
			aid260 = { "bandages", "potions", label = "260-300" },
		},
		mats = {},
		madeFrom = {},
		ranks = {
			{ name = "Journeyman", skill = 50, max = 150, trainers = {
				Horde = "Any First Aid trainer: Arnok (Orgrimmar), Mary Edras (Undercity), Pand Stonebinder (Thunder Bluff)",
				Alliance = "Any First Aid trainer: Shaina Fuller (Stormwind), Nissa Firestone (Ironforge), Dannelor (Darnassus)" } },
			{ name = "Expert", skill = 125, max = 225, trainers = {
				Horde = "Buy Expert First Aid - Under Wraps from Balai Lok'Wein (Dustwallow Marsh). Buy the Heavy Silk Bandage and Mageweave Bandage manuals too.",
				Alliance = "Buy Expert First Aid - Under Wraps from Deneb Walker (Arathi Highlands). Buy the Heavy Silk Bandage and Mageweave Bandage manuals too." } },
			{ name = "Artisan", skill = 225, level = 35, max = 300, trainers = {
				Horde = "Quest Triage, Doctor Gregory Victor (Hammerfall, Arathi Highlands). Bring about 90 Mageweave Cloth and 70 Runecloth.",
				Alliance = "Quest Triage, Doctor Gustaf VanHowzen (Theramore, Dustwallow Marsh). Bring about 90 Mageweave Cloth and 70 Runecloth." } },
		},
		steps = {
			{ lo = 1,   hi = 40,  crafts = 50, recipe = "Linen Bandage", choice = "aid1", option = "bandages", uses = { [LINEN] = 50 } },
			{ lo = 40,  hi = 75,  crafts = 49, recipe = "Heavy Linen Bandage", choice = "aid1", option = "bandages", uses = { [LINEN] = 98 },
				note = "Train Journeyman at 50." },
			{ lo = 1,   hi = 75,  crafts = 86, recipe = "Minor Healing Potion", choice = "aid1", option = "potions",
				uses = { [PEACEBLOOM] = 86, [MILD_SPICES] = 86, [EMPTY_VIAL] = 86 },
				note = "Mild Spices: Cooking Supply vendor. Vials: Alchemy Supply vendor. Train Journeyman at 50." },
			{ lo = 75,  hi = 80,  crafts = 16, recipe = "Heavy Linen Bandage", uses = { [LINEN] = 32 } },
			{ lo = 80,  hi = 90,  crafts = 12, recipe = "Wool Bandage", uses = { [WOOL] = 12 } },
			{ lo = 90,  hi = 115, crafts = 43, recipe = "Wool Bandage", choice = "aid90", option = "bandages", uses = { [WOOL] = 43 },
				note = "Bandages if you have the wool. The potions route is cheaper if you'd buy everything." },
			{ lo = 115, hi = 150, crafts = 54, recipe = "Heavy Wool Bandage", choice = "aid90", option = "bandages", uses = { [WOOL] = 108 } },
			{ lo = 90,  hi = 125, crafts = 54, recipe = "Simple Poultice", choice = "aid90", option = "potions",
				uses = { [SPIDER_ICHOR] = 54, [MILD_SPICES] = 54, [DALARAN_NOIR] = 54 },
				note = "Mild Spices: Cooking Supply vendor. Dalaran Noir: barkeeps." },
			{ lo = 125, hi = 150, crafts = 31, recipe = "Healing Potion", choice = "aid90", option = "potions",
				uses = { [BRUISEWEED] = 31, [HOT_SPICES] = 31, [LEADED_VIAL] = 31 },
				note = "Hot Spices and Leaded Vials aren't sold in starting zones, buy them in a capital." },
			{ lo = 150, hi = 180, crafts = 47, recipe = "Silk Bandage", uses = { [SILK] = 47 },
				note = "Last recipe the trainer teaches. You need the Expert book to pass 150." },
			{ lo = 180, hi = 210, crafts = 47, recipe = "Heavy Silk Bandage", uses = { [SILK] = 94 },
				note = "Learned from Manual: Heavy Silk Bandage (same vendor as the Expert book)." },
			{ lo = 210, hi = 225, crafts = 19, recipe = "Mageweave Bandage", uses = { [MAGEWEAVE] = 19 },
				note = "Learned from Manual: Mageweave Bandage (same vendor as the Expert book)." },
			{ lo = 225, hi = 240, crafts = 29, recipe = "Mageweave Bandage", uses = { [MAGEWEAVE] = 29 },
				note = "Needs the Triage quest done (level 35)." },
			{ lo = 240, hi = 260, crafts = 30, recipe = "Heavy Mageweave Bandage", uses = { [MAGEWEAVE] = 60 },
				note = "Taught by the Triage doctor at 240." },
			{ lo = 260, hi = 290, crafts = 47, recipe = "Runecloth Bandage", choice = "aid260", option = "bandages", uses = { [RUNECLOTH] = 47 },
				note = "Taught by the Triage doctor at 260." },
			{ lo = 290, hi = 300, crafts = 12, recipe = "Heavy Runecloth Bandage", choice = "aid260", option = "bandages", uses = { [RUNECLOTH] = 24 },
				note = "Taught by the Triage doctor at 290." },
			{ lo = 260, hi = 275, crafts = 20, recipe = "Runecloth Bandage", choice = "aid260", option = "potions", uses = { [RUNECLOTH] = 20 },
				note = "Taught by the Triage doctor at 260." },
			{ lo = 275, hi = 300, crafts = 30, recipe = "Major Healing Potion", choice = "aid260", option = "potions",
				uses = { [GOLDEN_SANSAM] = 30, [SOOTHING_SPICES] = 90, [CRYSTAL_VIAL] = 30 },
				note = { Horde = "Potions you can sell or use, instead of the last bandages. Manual: Major Healing Potion: AH if under 8g, else Pexmit (Mount Hyjal, 8g), or Ortak Lomgok's quest A Rest Without Pain (Elderwild, Hyjal).",
					Alliance = "Potions you can sell or use, instead of the last bandages. Manual: Major Healing Potion: AH if under 8g, else Pexmit (Mount Hyjal, 8g)." } },
		},
	},
	{
		-- Where to fish, like Mining: no crafts, nothing to buy but lures.
		key = "fishing", name = "Fishing", skillLine = 356, top = 300,
		choices = {},
		mats = {},
		madeFrom = {},
		ranks = {
			{ name = "Journeyman", skill = 50, level = 10, max = 150, trainers = {
				Horde = "Any Fishing trainer: Lumak (Orgrimmar), Armand Cromwell (Undercity), Kah Mistrunner (Thunder Bluff), Lau'Tiki (Sen'jin Village), Uthan Stillwater (Bloodhoof Village), Clyde Kellen (east of Brill), Baelann Swiftcurrent (Valanaar) or Fenn Fairweather (Shen'dar Village) on Zephras Isle",
				Alliance = "Any Fishing trainer: Arnold Leland (Stormwind), Grimnur Stonebrand (Ironforge), Astaia (Darnassus), Lee Brown (east of Goldshire), Paxton Ganter (Iceflow Lake), Androl Oakhand (Rut'theran Village), Baelann Swiftcurrent (Valanaar) or Fenn Fairweather (Shen'dar Village) on Zephras Isle" } },
			{ name = "Expert", skill = 125, level = 20, max = 225, trainers = {
				Horde = "Buy Expert Fishing - The Bass and You from Old Man Heming (Booty Bay, bottom of the middle of town), or on the AH. Buy a stack of Bright Baubles from him too.",
				Alliance = "Buy Expert Fishing - The Bass and You from Old Man Heming (Booty Bay, bottom of the middle of town), or on the AH. Buy a stack of Bright Baubles from him too." } },
			{ name = "Artisan", skill = 225, level = 35, max = 300, trainers = {
				Horde = "Quest Nat Pagle, Angler Extreme: Nat Pagle (Tidefury Cove, Dustwallow Marsh). Catch Feralas Ahi (Feralas, use Bright Baubles), Misty Reed Mahi Mahi (Swamp of Sorrows), Sar'theris Striker (Desolace) and Savage Coast Blue Sailfin (Stranglethorn).",
				Alliance = "Quest Nat Pagle, Angler Extreme: Nat Pagle (Tidefury Cove, Dustwallow Marsh). Catch Feralas Ahi (Feralas, use Bright Baubles), Misty Reed Mahi Mahi (Swamp of Sorrows), Sar'theris Striker (Desolace) and Savage Coast Blue Sailfin (Stranglethorn)." } },
		},
		steps = {
			{ lo = 1,   hi = 75,  recipe = "Fish a starting zone",
				zones = { Horde = "Durotar, Mulgore, Tirisfal Glades or Zephras Isle: any lake, pond or river (not inside a capital)",
					Alliance = "Elwynn Forest, Dun Morogh, Teldrassil or Zephras Isle: any lake, pond or river (not inside a capital)" },
				note = "Fishing Pole and Shiny Baubles: Fishing Supply or Trade Supply vendor, next to the trainer in capitals. Train Journeyman at 50 or you stop at 75." },
			{ lo = 75,  hi = 150, recipe = "Fish a capital city",
				zones = { Horde = "Orgrimmar, Undercity or Thunder Bluff. Also the Barrens, Silverpine Forest",
					Alliance = "Stormwind or Darnassus. Also Ironforge, Loch Modan, Westfall, Darkshore" },
				note = "Fish getting away? Use Nightcrawlers (Fishing Supply vendor, needs Fishing 50). Get the Expert book at 125." },
			{ lo = 150, hi = 225, recipe = "Fish Dustwallow Marsh",
				zones = { Horde = "Dustwallow Marsh (best). Also Alterac Mountains, Arathi Highlands, Desolace, Stranglethorn Vale, Swamp of Sorrows, Thousand Needles",
					Alliance = "Dustwallow Marsh (best). Also Alterac Mountains, Arathi Highlands, Desolace, Stranglethorn Vale, Swamp of Sorrows, Thousand Needles" },
				note = "Use Bright Baubles (Old Man Heming, Booty Bay). Nat Pagle's Artisan quest is here at 225, level 35." },
			{ lo = 225, hi = 300, recipe = "Fish the high zones",
				zones = { Horde = "Felwood, Feralas, the Hinterlands, Tanaris, Un'Goro Crater or Western Plaguelands",
					Alliance = "Felwood, Feralas, the Hinterlands, Tanaris, Un'Goro Crater or Western Plaguelands" },
				note = "Needs the Nat Pagle quest done. Bright Baubles are a must in these zones." },
		},
	},
}

ns.ALL_GUIDES = {}
for _, g in ipairs(ns.GUIDES) do table.insert(ns.ALL_GUIDES, g) end
for _, g in ipairs(ns.PANEL_GUIDES) do table.insert(ns.ALL_GUIDES, g) end

-- Gathered mats no guide uses. They always go to the surplus (AH) alt.
ns.EXTRA_MATS = {
	2452, 2453, 3355, 3369, 3818, 3819, 8836, 8845, 8846,
	13463, 13464, 13465, 13466, 13467, 13468,  -- herbs
	8169, 8170, 8171,                          -- Thick Hide, Rugged Leather, Rugged Hide
	7911, 10620, 11370, 7909, 7910, 3864, 1529, 1705,  -- Truesilver/Thorium/Dark Iron Ore, gems
	10939,                                     -- Greater Magic Essence (split it for Lesser)
}

local NAMES = {
	[PEACEBLOOM] = "Peacebloom", [SILVERLEAF] = "Silverleaf", [MAGEROYAL] = "Mageroyal",
	[EARTHROOT] = "Earthroot", [BRIARTHORN] = "Briarthorn", [STRANGLEKELP] = "Stranglekelp",
	[KINGSBLOOD] = "Kingsblood", [LIFEROOT] = "Liferoot", [ARTHAS_TEARS] = "Arthas' Tears",
	[SUNGRASS] = "Sungrass", [BLINDWEED] = "Blindweed", [FIREFIN] = "Firefin Snapper", [FIRE_OIL] = "Fire Oil",
	[PURPLE_LOTUS] = "Purple Lotus", [ELIXIR_WISDOM] = "Elixir of Wisdom",
	[STONESCALE_EEL] = "Stonescale Eel", [STONESCALE_OIL] = "Stonescale Oil", [IRONWEB_SILK] = "Ironweb Spider Silk",
	[SCRAPS] = "Ruined Leather Scraps", [LIGHT_LEATHER] = "Light Leather", [LIGHT_HIDE] = "Light Hide",
	[MEDIUM_LEATHER] = "Medium Leather", [MEDIUM_HIDE] = "Medium Hide", [HEAVY_LEATHER] = "Heavy Leather",
	[HEAVY_HIDE] = "Heavy Hide", [THICK_LEATHER] = "Thick Leather", [CURED_LIGHT] = "Cured Light Hide",
	[CURED_MEDIUM] = "Cured Medium Hide", [CURED_HEAVY] = "Cured Heavy Hide", [FINE_BELT] = "Fine Leather Belt",
	[LINEN] = "Linen Cloth", [WOOL] = "Wool Cloth", [SILK] = "Silk Cloth", [MAGEWEAVE] = "Mageweave Cloth",
	[BOLT_LINEN] = "Bolt of Linen Cloth", [BOLT_WOOL] = "Bolt of Woolen Cloth",
	[BOLT_SILK] = "Bolt of Silk Cloth", [BOLT_MAGEWEAVE] = "Bolt of Mageweave",
	[SHADOWGEM] = "Shadowgem", [IRIDESCENT_PEARL] = "Iridescent Pearl", [BLACK_PEARL] = "Black Pearl",
	[GOLDEN_PEARL] = "Golden Pearl", [COPPER_ROD] = "Copper Rod", [SILVER_ROD] = "Silver Rod",
	[GOLDEN_ROD] = "Golden Rod", [TRUESILVER_ROD] = "Truesilver Rod", [ARCANITE_ROD] = "Arcanite Rod",
	[MOTE_OF_MAGIC] = "Mote of Magic",
	[COPPER_ORE] = "Copper Ore", [TIN_ORE] = "Tin Ore", [SILVER_ORE] = "Silver Ore", [IRON_ORE] = "Iron Ore",
	[GOLD_ORE] = "Gold Ore", [MITHRIL_ORE] = "Mithril Ore",
	[COPPER_BAR] = "Copper Bar", [TIN_BAR] = "Tin Bar", [BRONZE_BAR] = "Bronze Bar", [SILVER_BAR] = "Silver Bar",
	[IRON_BAR] = "Iron Bar", [GOLD_BAR] = "Gold Bar", [STEEL_BAR] = "Steel Bar", [MITHRIL_BAR] = "Mithril Bar",
	[THORIUM_BAR] = "Thorium Bar", [TRUESILVER_BAR] = "Truesilver Bar",
	[ROUGH_STONE] = "Rough Stone", [COARSE_STONE] = "Coarse Stone", [HEAVY_STONE] = "Heavy Stone", [SOLID_STONE] = "Solid Stone",
	[DENSE_STONE] = "Dense Stone",
	[ROUGH_GS] = "Rough Grinding Stone", [COARSE_GS] = "Coarse Grinding Stone",
	[HEAVY_GS] = "Heavy Grinding Stone", [SOLID_GS] = "Solid Grinding Stone", [DENSE_GS] = "Dense Grinding Stone",
	[RUNECLOTH] = "Runecloth", [BOLT_RUNECLOTH] = "Bolt of Runecloth", [RUNE_THREAD] = "Rune Thread", [BLACK_DYE] = "Black Dye",
	[2452] = "Swiftthistle", [2453] = "Bruiseweed", [3355] = "Wild Steelbloom", [3358] = "Khadgar's Whisker",
	[3369] = "Grave Moss", [3818] = "Fadeleaf", [3819] = "Wintersbite", [GOLDTHORN] = "Goldthorn",
	[4625] = "Firebloom", [8845] = "Ghost Mushroom", [8846] = "Gromsblood",
	[13463] = "Dreamfoil", [13464] = "Golden Sansam", [13465] = "Mountain Silversage",
	[13466] = "Plaguebloom", [13467] = "Icecap", [13468] = "Black Lotus",
	[8169] = "Thick Hide", [8170] = "Rugged Leather", [8171] = "Rugged Hide",
	[7911] = "Truesilver Ore", [10620] = "Thorium Ore", [11370] = "Dark Iron Ore",
	[7909] = "Aquamarine", [7910] = "Star Ruby", [3864] = "Citrine", [1529] = "Jade", [1705] = "Lesser Moonstone",
	[EMPTY_VIAL] = "Empty Vial", [LEADED_VIAL] = "Leaded Vial", [CRYSTAL_VIAL] = "Crystal Vial",
	[SALT] = "Salt", [COARSE_THREAD] = "Coarse Thread", [FINE_THREAD] = "Fine Thread",
	[SILKEN_THREAD] = "Silken Thread", [HEAVY_SILKEN_THREAD] = "Heavy Silken Thread",
	[GRAY_DYE] = "Gray Dye", [RED_DYE] = "Red Dye", [GREEN_DYE] = "Green Dye", [MOSS_AGATE] = "Moss Agate",
	[IRON_BUCKLE] = "Iron Buckle", [MAPLE_SEED] = "Maple Seed", [STRANGLETHORN_SEED] = "Stranglethorn Seed",
	[BLUE_DYE] = "Blue Dye", [SIMPLE_WOOD] = "Simple Wood", [HEART_OF_FIRE] = "Heart of Fire", [RED_POWER_CRYSTAL] = "Red Power Crystal",
	[CORE_OF_EARTH] = "Core of Earth", [BLUE_POWER_CRYSTAL] = "Blue Power Crystal",
	[WEAK_FLUX] = "Weak Flux", [STRONG_FLUX] = "Strong Flux", [COAL] = "Coal",
	[RAW_SMALLFISH] = "Raw Brilliant Smallfish", [RAW_MACKEREL] = "Raw Slitherskin Mackerel",
	[WOLF_MEAT] = "Stringy Wolf Meat", [BOAR_MEAT] = "Chunk of Boar Meat",
	[RAW_MUD_SNAPPER] = "Raw Longjaw Mud Snapper", [RAW_ALBACORE] = "Raw Rainbow Fin Albacore",
	[BEAR_MEAT] = "Bear Meat", [STRIDER_MEAT] = "Strider Meat", [RED_APPLE] = "Shiny Red Apple",
	[RAW_CATFISH] = "Raw Bristle Whisker Catfish", [TANGY_CLAM] = "Tangy Clam Meat", [RAPTOR_EGG] = "Raptor Egg",
	[RAPTOR_FLESH] = "Raptor Flesh", [RAW_MITHRIL_TROUT] = "Raw Mithril Head Trout", [TURTLE_MEAT] = "Turtle Meat",
	[RAW_YELLOWTAIL] = "Raw Spotted Yellowtail", [RAW_REDGILL] = "Raw Redgill", [RAW_NIGHTFIN] = "Raw Nightfin Snapper",
	[SPRING_WATER] = "Refreshing Spring Water", [MILD_SPICES] = "Mild Spices", [HOT_SPICES] = "Hot Spices",
	[SOOTHING_SPICES] = "Soothing Spices", [SPIDER_ICHOR] = "Spider Ichor", [DALARAN_NOIR] = "Bottle of Dalaran Noir",
}

-- Lookups: which guides a raw mat belongs to (in guide order, the first one
-- that still needs it wins), and every item worth counting.
ns.GUIDES_FOR, ns.IS_EXTRA, ns.TRACKED = {}, {}, {}
for _, g in ipairs(ns.GUIDES) do
	g.raw = {}
	for _, id in ipairs(g.mats) do
		g.raw[id] = true
		ns.GUIDES_FOR[id] = ns.GUIDES_FOR[id] or {}
		table.insert(ns.GUIDES_FOR[id], g)
		ns.TRACKED[id] = true
	end
	for id in pairs(g.madeFrom) do ns.TRACKED[id] = true end
	-- Vendor items and in-between items too, so bank snapshots include them
	-- for the guide panel.
	for _, step in ipairs(g.steps) do
		for id in pairs(step.uses or {}) do ns.TRACKED[id] = true end
		for id in pairs(step.makes or {}) do ns.TRACKED[id] = true end
	end
end
for _, id in ipairs(ns.EXTRA_MATS) do
	if not ns.GUIDES_FOR[id] then
		ns.IS_EXTRA[id] = true
		ns.TRACKED[id] = true
	end
end
-- Everything the bag, bank and mailbox snapshots count: the routed items,
-- plus what the panel-only guides use (shown on the panel, never routed).
ns.COUNTED = {}
for id in pairs(ns.TRACKED) do ns.COUNTED[id] = true end
for _, g in ipairs(ns.PANEL_GUIDES) do
	for _, step in ipairs(g.steps) do
		for id in pairs(step.uses or {}) do ns.COUNTED[id] = true end
	end
end
for id, name in pairs(NAMES) do ns.MAT_NAMES[id] = name end
ns.GUIDE_NAMES = NAMES
