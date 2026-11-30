local _, ns = ...

-- Cha-ching: when you mine, pick a herb, skin or disenchant, play a cash
-- register sound and float what the haul sells for (AH price, vendor price
-- for things that can't be auctioned) up from your character. Any other loot
-- does the same when it is worth more than a gold.
-- /mb ching turns it off and on; /mb ching sound, /mb ching text, /mb ching loot, /mb ching test.

local WINDOW = 2.5 -- seconds after the cast in which loot counts as its result
local BIG = 10000  -- copper: other loot rings when it is worth more than this
local SOUND = "Interface\\AddOns\\MatBroker\\Sounds\\chaching.mp3"

-- Which cast is a gather ------------------------------------------------------

local GATHER_SPELLS = { 2575, 2366, 8613, 13262 } -- Mining, Herb Gathering, Skinning, Disenchant
local NAMES = {
	["Mining"] = true, ["Herb Gathering"] = true, ["Herbalism"] = true,
	["Skinning"] = true, ["Disenchant"] = true,
}

local function spellName(id)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(id)
		return info and info.name
	end
	return GetSpellInfo and (GetSpellInfo(id))
end

local known, localized = {}, false

-- The event arguments differ between clients (spell ID, or spell name), so
-- look at all of them; a spell counts by its name, whatever its number.
local function isGather(...)
	if not localized then
		localized = true
		for _, id in ipairs(GATHER_SPELLS) do
			known[id] = true
			local name = spellName(id)
			if name then NAMES[name] = true end
		end
	end
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "number" then
			if known[v] == nil then
				local name = spellName(v)
				known[v] = name ~= nil and NAMES[name] == true
			end
			if known[v] then return true end
		elseif type(v) == "string" and NAMES[v] then
			return true
		end
	end
	return false
end

-- The pop-up ------------------------------------------------------------------

local RISE, LIFE = 110, 1.8 -- pixels travelled, seconds on screen
local START_Y = 70          -- above the middle of the screen, about head height
local pool = {}

local function makeFloat()
	local f = CreateFrame("Frame", nil, UIParent)
	f:SetSize(10, 10)
	f:SetFrameStrata("HIGH")
	f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
	f.text:SetPoint("CENTER")
	local font = f.text:GetFont() or STANDARD_TEXT_FONT
	if font then f.text:SetFont(font, 26, "THICKOUTLINE") end
	f.text:SetTextColor(1, 0.85, 0.2)
	f:SetScript("OnUpdate", function(self, elapsed)
		self.t = self.t + elapsed
		local p = self.t / LIFE
		if p >= 1 then
			self:Hide()
			pool[#pool + 1] = self
			return
		end
		local eased = 1 - (1 - p) * (1 - p) -- fast at first, then settling
		self:ClearAllPoints()
		self:SetPoint("CENTER", UIParent, "CENTER", 0, START_Y + RISE * eased)
		self:SetAlpha(p < 0.6 and 1 or (1 - (p - 0.6) / 0.4))
	end)
	return f
end

local function float(msg)
	local f = table.remove(pool) or makeFloat()
	f.t = 0
	f.text:SetText(msg)
	f:ClearAllPoints()
	f:SetPoint("CENTER", UIParent, "CENTER", 0, START_Y)
	f:SetAlpha(1)
	f:Show()
end

local function ching()
	local ok, played = pcall(PlaySoundFile, SOUND, "Master")
	if ok and played then return end
	-- Our file didn't play: the game's own coin sound.
	if PlaySound then
		pcall(PlaySound, (SOUNDKIT and SOUNDKIT.LOOT_WINDOW_COIN_SOUND) or 120, "Master")
	end
end

function ns.Ching(copper)
	if ns.db.ching == false or not copper or copper <= 0 then return end
	if ns.db.chingSound ~= false then ching() end
	if ns.db.chingText ~= false then float("+" .. ns.Money(copper)) end
end

-- What the gather gave --------------------------------------------------------

local function worth(link, qty)
	local id = tonumber(link:match("item:(%d+)"))
	if not id then return 0 end
	local suffix = link:match("item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)")
	if suffix == "0" then suffix = nil end
	local each = ns.FarmPrice({ id = id, link = link, suffix = suffix })
	return (each or 0) * qty
end

local pending -- { done = time the cast finished, read = loot window seen, chat = copper }
local rang = 0 -- when a gather last rang from the loot window

ns.On("UNIT_SPELLCAST_SUCCEEDED", function(unit, ...)
	if unit ~= "player" or not isGather(...) then return end
	pending = { done = GetTime() }
end)

local function lootOpened()
	local p = pending
	if not p or p.read or GetTime() - p.done > WINDOW then return end
	if not (GetNumLootItems and GetLootSlotLink and GetLootSlotInfo) then return end
	local total, any = 0, false
	for i = 1, GetNumLootItems() or 0 do
		local link = GetLootSlotLink(i)
		if link and link:find("item:", 1, true) then
			local _, _, qty = GetLootSlotInfo(i)
			total = total + worth(link, tonumber(qty) or 1)
			any = true
		end
	end
	if not any then return end
	p.read = true
	pending = nil
	rang = GetTime()
	ns.Ching(total)
end

pcall(ns.On, "LOOT_READY", lootOpened)
pcall(ns.On, "LOOT_OPENED", lootOpened)

-- Adds up loot lines that arrive together and rings once they stop.
local function collect(bucket, value, done)
	bucket.sum = (bucket.sum or 0) + value
	bucket.stamp = (bucket.stamp or 0) + 1
	local stamp = bucket.stamp
	C_Timer.After(0.4, function()
		if bucket.stamp ~= stamp then return end
		local sum = bucket.sum
		bucket.sum = nil
		done(sum)
	end)
end

local big = {}

-- Fed by the farming recorder's chat-loot handler (your own loot only).
function ns.GatherLoot(link, qty)
	local now = GetTime()
	local p = pending
	if p and now - p.done <= WINDOW then
		-- A gather whose loot window couldn't be read: the chat lines that
		-- follow the cast are its result.
		collect(p, worth(link, qty), function(sum)
			if pending == p then pending = nil end
			ns.Ching(sum)
		end)
		return
	end
	if now - rang <= WINDOW then return end -- the gather that just rang
	-- Anything else: only a stack worth more than a gold.
	if ns.db.chingBig == false then return end
	local value = worth(link, qty)
	if value > BIG then collect(big, value, ns.Ching) end
end

-- /mb ching ---------------------------------------------------------------------

function ns.ChingCommand(rest)
	local cmd = (rest or ""):lower()
	local function state(v) return v ~= false and "on" or "off" end
	if cmd == "" then
		ns.db.ching = ns.db.ching == false
		ns.Print("cha-ching on gathering and disenchanting:", state(ns.db.ching))
	elseif cmd == "sound" then
		ns.db.chingSound = ns.db.chingSound == false
		ns.Print("cha-ching sound:", state(ns.db.chingSound))
	elseif cmd == "text" then
		ns.db.chingText = ns.db.chingText == false
		ns.Print("cha-ching amount over your head:", state(ns.db.chingText))
	elseif cmd == "loot" then
		ns.db.chingBig = ns.db.chingBig == false
		ns.Print("cha-ching on any loot worth more than a gold:", state(ns.db.chingBig))
	elseif cmd == "test" then
		local was = ns.db.ching
		ns.db.ching = true
		ns.Ching(12345)
		ns.db.ching = was
	else
		ns.Print("/mb ching  - turn it off or on   ·   /mb ching sound   ·   /mb ching text   ·   /mb ching loot  - any loot over a gold   ·   /mb ching test")
	end
end
