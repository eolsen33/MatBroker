local _, ns = ...

-- Disenchant log: every item you disenchant is recorded with what came out,
-- so the tooltip and the "My DEs" tab can show what an item really gives you
-- on average (Data.lua only has the vanilla tables) next to its AH and vendor
-- price. Saved per realm in realm.de[itemID] = { n, link, out = { [matID] =
-- { n = times it dropped, qty = total } } }.

local DISENCHANT = 13262
local LOOT_WINDOW = 5     -- seconds after the cast in which loot counts as the result
local MIN_OWN = 10        -- fewer disenchants of an item than this: lean on similar items
local SMALL_SAMPLE = 20
local MAX_SCAN_IDS = 40
local GREY, GREEN, PURPLE, YELLOW = "|cff9d9d9d", "|cff40ff40", "|cff9d7cff", "|cffffff60"

local function store()
	local realm = ns.Realm()
	realm.de = realm.de or {}
	return realm.de
end

local function itemID(link)
	return tonumber(link) or (type(link) == "string" and tonumber(link:match("item:(%d+)"))) or nil
end

-- Trace --------------------------------------------------------------------
-- The last few spellcast, lock and loot events, kept in the saved variables
-- so a disenchant that wasn't counted can be diagnosed after a /reload.

local MAX_TRACE = 200

local function trace(...)
	if not MatBrokerDB or not (ns.db and ns.db.deTrace) then return end -- off unless /mb de trace on
	local t = MatBrokerDB.deTrace or {}
	MatBrokerDB.deTrace = t
	local parts = { string.format("%.2f", GetTime()) }
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
	t[#t + 1] = table.concat(parts, " ")
	while #t > MAX_TRACE do table.remove(t, 1) end
end

-- Which cast is a disenchant ----------------------------------------------

local function spellName(id)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(id)
		return info and info.name
	end
	return GetSpellInfo and (GetSpellInfo(id))
end

local deName
local isDESpell = { [DISENCHANT] = true }

-- The event arguments differ between clients (spell ID, or spell name), so
-- look at all of them. A spell ID we don't know counts if it is named like
-- Disenchant, in case Forever renumbered it.
local function isDE(...)
	deName = deName or spellName(DISENCHANT) or "Disenchant"
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "number" then
			if isDESpell[v] == nil then
				local name = spellName(v)
				isDESpell[v] = name ~= nil and (name == deName or name == "Disenchant")
			end
			if isDESpell[v] then return true end
		elseif v == deName then
			return true
		end
	end
	return false
end

-- Which item it was cast on ------------------------------------------------
-- Three ways, best first: the bag slot the cast locked, the cast's target
-- name, and whichever disenchantable item left the bags.

local GetLink = (C_Container and C_Container.GetContainerItemLink) or _G.GetContainerItemLink

local cast, pending, lastLock

local function newCast(target)
	local now = GetTime()
	cast = { t = now, bags = ns.BagTally() }
	if type(target) == "string" and target ~= "" then
		cast.name = target
		cast.id = ns.BagItemByName(target)
	end
end

local function spellNames(...)
	local out = {}
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "number" then out[#out + 1] = tostring(spellName(v)) end
	end
	return table.concat(out, "/")
end

ns.On("UNIT_SPELLCAST_SENT", function(unit, target, ...)
	if unit ~= "player" then return end
	trace("SENT", isDE(target, ...) and "DE" or "-", target, spellNames(...), ...)
	if isDE(target, ...) then newCast(target) end
end)

ns.On("UNIT_SPELLCAST_START", function(unit, ...)
	if unit ~= "player" then return end
	trace("START", isDE(...) and "DE" or "-", spellNames(...), ...)
	if not isDE(...) then return end
	if not cast or GetTime() - cast.t > 1 then newCast() end
end)

ns.On("ITEM_LOCKED", function(bag, slot)
	if not slot or not GetLink then return end
	local link = GetLink(bag, slot)
	if not link then return end
	local now = GetTime()
	lastLock = { link = link, t = now }
	trace("LOCK", bag, slot, itemID(link), cast and "casting" or (pending and "pending") or "-")
	if cast and not cast.link and now - cast.t < 6 then
		cast.link = link
	elseif pending and not pending.link and not pending.finished and now - pending.done < 1 then
		-- Forever locks the item as the cast finishes, not when it starts.
		pending.link = link
	end
end)

local function resolve(p)
	local link = p.link
	if link and p.name then
		local info = ns.ItemInfo(link)
		if info and info.name ~= p.name then link = nil end -- locked something else
	end
	if link then return itemID(link), link end
	if p.id then return p.id end
	if p.bags then
		local now, found, count = ns.BagTally(), nil, 0
		for id, n in pairs(p.bags) do
			if (now[id] or 0) < n and ns.DETable(ns.ItemInfo(id)) then found, count = id, count + 1 end
		end
		if count == 1 then return found end
	end
end

-- Recording ------------------------------------------------------------------

local warned

local function record(id, link, out)
	local s = store()
	local rec = s[id] or { n = 0, out = {} }
	s[id] = rec
	rec.n = rec.n + 1
	local info = ns.ItemInfo(link or id)
	rec.link = link or (info and info.link) or rec.link
	local parts, worth, priced = {}, 0, true
	for mat, qty in pairs(out) do
		local o = rec.out[mat] or { n = 0, qty = 0 }
		rec.out[mat] = o
		o.n, o.qty = o.n + 1, o.qty + qty
		parts[#parts + 1] = qty .. " " .. ns.MatName(mat)
		local price = ns.Price(mat)
		if price then worth = worth + price * qty else priced = false end
	end
	if ns.db.deChat ~= false then
		table.sort(parts)
		local value = ns.DEValue(rec)
		ns.Print(string.format("%s gave %s%s. %d so far%s",
			rec.link or ("item:" .. id), table.concat(parts, ", "),
			priced and (" (" .. ns.Money(worth * (1 - ns.db.ahCut)) .. ")") or "",
			rec.n, value and (", averaging " .. ns.Money(value) .. " each.") or "."))
	end
	ns.Refresh()
end

local function finish(p)
	if p.finished then return end
	p.finished = true
	if pending == p then pending = nil end
	local id, link = resolve(p)
	local out = p.read and p.out or p.chat
	local how = p.read and "window" or "chat"
	if (not out or not next(out)) and p.bags then
		-- Neither the loot window nor chat said what dropped: take whatever
		-- the bags gained since the cast began.
		out, how = {}, "bags"
		for mat, n in pairs(ns.BagTally()) do
			local gain = n - (p.bags[mat] or 0)
			if gain > 0 and mat ~= id then out[mat] = gain end
		end
	end
	local got = {}
	for mat, n in pairs(out or {}) do got[#got + 1] = mat .. "x" .. n end
	trace("FINISH", "item", tostring(id), "via", p.link and "lock" or p.id and "name" or "diff", "loot", how, table.concat(got, ","))
	if not out or not next(out) then return end
	if not id then
		if not warned then
			warned = true
			ns.Print("saw a disenchant but couldn't tell which item it was, so it wasn't counted.")
		end
		return
	end
	record(id, link, out)
end

ns.On("UNIT_SPELLCAST_SUCCEEDED", function(unit, ...)
	if unit ~= "player" then return end
	trace("DONE", isDE(...) and "DE" or "-", spellNames(...), ...)
	if not isDE(...) then return end
	local p = cast or {}
	cast = nil
	p.done = GetTime()
	pending = p
	-- The loot window normally finishes it sooner; this is for a client
	-- where only the chat line tells us what dropped.
	C_Timer.After(2, function() finish(p) end)
end)

local function lootOpened()
	local p = pending
	trace("LOOTWIN", p and "pending" or "-", GetNumLootItems and GetNumLootItems() or "noapi")
	if not p or p.read or GetTime() - p.done > LOOT_WINDOW then return end
	if not (GetNumLootItems and GetLootSlotLink and GetLootSlotInfo) then return end
	local out, any = {}, false
	for i = 1, GetNumLootItems() or 0 do
		local id = itemID(GetLootSlotLink(i))
		if id then
			local _, _, qty = GetLootSlotInfo(i)
			out[id] = (out[id] or 0) + (tonumber(qty) or 1)
			any = true
		end
	end
	if not any then return end
	p.read, p.out = true, out
	C_Timer.After(0.3, function() finish(p) end) -- let the bags catch up first
end

pcall(ns.On, "LOOT_READY", lootOpened)
pcall(ns.On, "LOOT_OPENED", lootOpened)

-- Chat says what dropped when the loot window didn't. Any wording counts
-- ("You receive loot", "You receive item", "You create"), since right after
-- a disenchant it can only be the result.
ns.On("CHAT_MSG_LOOT", function(text)
	if type(text) ~= "string" then return end
	local p = pending
	local live = p and not p.read and GetTime() - p.done <= LOOT_WINDOW
	trace("CHATLOOT", live and "pending" or "-", (text:gsub("|", "!")))
	if not live then return end
	local id = itemID(text)
	if not id then return end
	local n = tonumber(text:match("|h|r%s*x(%d+)") or text:match("|h%s*x(%d+)")) or 1
	p.chat = p.chat or {}
	p.chat[id] = (p.chat[id] or 0) + n
end)

-- Averages -------------------------------------------------------------------

-- The record to judge an item by: its own once there are enough, otherwise
-- every recorded item in the same disenchant bracket (same quality, armor or
-- weapon, item level band). Returns record, "item" or "similar".
function ns.DEStats(item)
	local id = itemID(item)
	if not id then return nil end
	local s = store()
	local own = s[id]
	if own and own.n >= MIN_OWN then return own, "item" end
	local bracket = ns.DETable(ns.ItemInfo(item))
	if bracket then
		local sum = { n = 0, out = {} }
		for other, rec in pairs(s) do
			if ns.DETable(ns.ItemInfo(other)) == bracket then
				sum.n = sum.n + rec.n
				for mat, o in pairs(rec.out) do
					local t = sum.out[mat] or { n = 0, qty = 0 }
					sum.out[mat] = t
					t.n, t.qty = t.n + o.n, t.qty + o.qty
				end
			end
		end
		if sum.n > (own and own.n or 0) then return sum, "similar" end
	end
	if own then return own, "item" end
end

-- Average value of one disenchant after the AH cut, and the mats behind it:
-- value (nil when a mat has no price), rows { id, avg, chance, price, value },
-- mats without a price.
function ns.DEValue(rec)
	local rows, total, missing = {}, 0, nil
	local keep = 1 - ns.db.ahCut
	for mat, o in pairs(rec.out) do
		local avg = o.qty / rec.n
		local price = ns.Price(mat)
		local value = price and avg * price * keep
		if value then total = total + value else missing = (missing or 0) + 1 end
		rows[#rows + 1] = { id = mat, avg = avg, chance = o.n / rec.n, price = price, value = value }
	end
	table.sort(rows, function(a, b)
		if a.avg ~= b.avg then return a.avg > b.avg end
		return a.id < b.id
	end)
	return (not missing) and total or nil, rows, missing
end

local function ahPrice(id, link)
	-- "of the Bear" gear shares an item ID across suffixes; only the link
	-- gives the right price.
	local suffix = link and link:match("item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)")
	if suffix and suffix ~= "0" then
		local api = Auctionator and Auctionator.API and Auctionator.API.v1
		if not (api and api.GetAuctionPriceByItemLink) or ns.db.source == "scan" or ns.db.source == "manual" then return nil end
		local ok, price = pcall(api.GetAuctionPriceByItemLink, "MatBroker", link)
		return ok and price or nil
	end
	return (ns.Price(id))
end

-- Everything the tooltip and the tab show for one item, or nil when nothing
-- like it has been disenchanted yet. `best` is what to do with one you own
-- ("de", "ah" or "vendor"; the AH side after its cut); `buyProfit` is what
-- buying one at the AH price and disenchanting it makes.
function ns.DEVerdict(item)
	local rec, scope = ns.DEStats(item)
	if not rec then return nil end
	local id = itemID(item)
	local info = ns.ItemInfo(item)
	local link = type(item) == "string" and item or (info and info.link) or nil
	local v = { rec = rec, scope = scope, id = id, link = link }
	v.value, v.rows, v.missing = ns.DEValue(rec)
	v.vendor = info and info.sellPrice or 0
	local bound = info and (info.bindType == 1 or info.bindType == 4)
	v.ah = (not bound) and ahPrice(id, link) or nil
	if v.value then
		local best, top = "de", v.value
		if v.ah and v.ah * (1 - ns.db.ahCut) > top then best, top = "ah", v.ah * (1 - ns.db.ahCut) end
		if v.vendor > top then best = "vendor" end
		v.best = best
		if v.ah then v.buyProfit = v.value - v.ah end
	end
	return v
end

local BEST = { de = "disenchant it", ah = "sell it on the AH", vendor = "vendor it" }

-- Tooltip: exactly what your disenchants have given, the average value of
-- one, and what to do with the item. Returns true when it added lines.
function ns.AddDELines(tooltip, link)
	local v = ns.DEVerdict(link)
	if not v then return false end
	local what = v.scope == "item" and "of this item" or "items like this"
	local small = v.rec.n < SMALL_SAMPLE and (GREY .. " (small sample)|r") or ""
	tooltip:AddLine(" ")
	tooltip:AddLine(PURPLE .. "Your disenchants:|r " .. v.rec.n .. " " .. what .. small, 1, 1, 1)
	local keep = 1 - ns.db.ahCut
	for _, r in ipairs(v.rows) do
		local got = v.rec.out[r.id].qty
		tooltip:AddDoubleLine("  " .. got .. " " .. ns.MatName(r.id),
			r.price and ns.Money(r.price * got * keep) or (GREY .. "no price|r"), 1, 1, 1, 1, 1, 1)
	end
	if not v.value then
		tooltip:AddLine(GREY .. "Missing prices for " .. v.missing .. " mat(s). Scan the AH with /mb scan.|r")
		return true
	end
	tooltip:AddDoubleLine("Total (after AH cut)", ns.Money(v.value * v.rec.n), 1, 1, 1, 1, 1, 1)
	tooltip:AddDoubleLine(GREEN .. "Average per disenchant|r", ns.Money(v.value), 1, 1, 1, 1, 1, 1)
	tooltip:AddLine(GREEN .. "Best: " .. BEST[v.best] .. ".|r")
	if v.buyProfit and v.buyProfit > 0 then
		tooltip:AddLine(GREEN .. "Buying at the AH price to disenchant makes " .. ns.Money(v.buyProfit) .. GREEN .. " each.|r")
	elseif v.buyProfit then
		tooltip:AddLine(YELLOW .. "Buying at the AH price to disenchant loses " .. ns.Money(-v.buyProfit) .. YELLOW .. " each.|r")
	end
	return true
end

-- Rows for the My DEs tab, most disenchanted first. Always the item's own
-- numbers here, however few.
function ns.DEList()
	local list = {}
	for id, rec in pairs(store()) do
		local v = ns.DEVerdict(rec.link or id) or {}
		if v.rec ~= rec then
			v = { rec = rec, id = id, link = rec.link, vendor = v.vendor or 0, ah = v.ah }
			v.value = ns.DEValue(rec)
			if v.value then
				local top = v.value
				v.best = "de"
				if v.ah and v.ah * (1 - ns.db.ahCut) > top then v.best, top = "ah", v.ah * (1 - ns.db.ahCut) end
				if v.vendor > top then v.best = "vendor" end
				if v.ah then v.buyProfit = v.value - v.ah end
			end
		end
		list[#list + 1] = v
	end
	table.sort(list, function(a, b)
		if a.rec.n ~= b.rec.n then return a.rec.n > b.rec.n end
		return a.id < b.id
	end)
	return list
end

-- Disenchanted gear without a random suffix, and anything it gave that isn't
-- a known mat, so the window's Scan button prices them too.
function ns.DEScanIDs()
	local out, seen = {}, {}
	local function add(id)
		if not seen[id] and not ns.IS_MAT[id] then seen[id] = true; out[#out + 1] = id end
	end
	for id, rec in pairs(store()) do
		local suffix = rec.link and rec.link:match("item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)")
		local info = ns.ItemInfo(id)
		if (not suffix or suffix == "0") and not (info and (info.bindType == 1 or info.bindType == 4)) then add(id) end
		for mat in pairs(rec.out) do add(mat) end
	end
	table.sort(out)
	while #out > MAX_SCAN_IDS do table.remove(out) end
	return out
end

-- /mb de ---------------------------------------------------------------------

function ns.DECommand(rest)
	local cmd, arg = (rest or ""):match("^(%S*)%s*(.-)$")
	cmd = cmd:lower()
	if cmd == "trace" then
		if arg:lower() == "off" or arg:lower() == "on" then
			ns.db.deTrace = arg:lower() == "on"
			if not ns.db.deTrace then MatBrokerDB.deTrace = nil end
			ns.Print("disenchant trace:", ns.db.deTrace and "on" or "off")
		else
			local t = MatBrokerDB.deTrace or {}
			for i = math.max(1, #t - 25), #t do ns.Print(t[i]) end
			ns.Print(#t .. " trace lines kept (/mb de trace off stops it).")
		end
	elseif cmd == "chat" then
		ns.db.deChat = ns.db.deChat == false
		ns.Print("a chat line for each disenchant:", ns.db.deChat and "on" or "off")
	elseif cmd == "reset" then
		local s = store()
		if arg:lower() == "all" then
			for id in pairs(s) do s[id] = nil end
			ns.Print("disenchant log cleared.")
		else
			local id = itemID(arg)
			if not id and arg ~= "" then
				for other, rec in pairs(s) do
					local info = ns.ItemInfo(rec.link or other)
					if info and info.name:lower() == arg:lower() then id = other break end
				end
			end
			if id and s[id] then
				s[id] = nil
				ns.Print("forgot the disenchants of", ns.MatName(id) .. ".")
			else
				ns.Print("usage: /mb de reset <item name or shift-click link>, or /mb de reset all")
			end
		end
		ns.Refresh()
	else
		ns.ShowTab("de")
	end
end
