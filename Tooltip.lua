local _, ns = ...

local GREY, GREEN, RED, PURPLE, YELLOW = "|cff9d9d9d", "|cff40ff40", "|cffff5555", "|cff9d7cff", "|cffffff60"

-- Herbs and skins: which alt they go to.
local function addRouteLines(tooltip, id)
	local r = ns.Route(id)
	if not r then return end
	local surplus = r.surplusTo and ("send to " .. ns.MailName(r.surplusTo)) or "sell on the AH"
	if r.extra then
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r", YELLOW .. "Not in a guide: " .. surplus .. "|r")
	elseif not r.crafter then
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r", GREY .. "Log in your " .. r.guide.name .. " alt once|r")
	elseif r.need > 0 then
		local _, myName = ns.Me()
		local who = r.crafter == myName and "Keep" or ("Send to " .. ns.MailName(r.crafter))
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r " .. GREEN .. who .. "|r",
			GREEN .. string.format("%d more for %s %d", r.need, r.guide.name, r.skill) .. "|r")
	else
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r " .. YELLOW .. "Surplus|r",
			YELLOW .. surplus .. "|r" .. GREY .. " (" .. r.crafter .. " has enough)|r")
	end
	local to = r.crafter or r.surplusTo
	local mailed = ns.Mailed(to, id)
	if mailed > 0 then
		tooltip:AddDoubleLine(GREY .. "Mailed to " .. to .. " so far|r", GREY .. mailed .. "|r")
	end
end

-- Whites no guide tracks: sellable ones go to the AH seller with the surplus.
local function addWhiteLines(tooltip, id, link)
	if not ns.db.mailWhites then return end
	local status = ns.WhiteStatus(id, link)
	if not status then return end
	local to = ns.SurplusAlt()
	local _, myName = ns.Me()
	if status == "keep" then
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r " .. GREEN .. "Keep|r", GREY .. "kept on this character (/mb keep)|r")
	elseif to and to ~= myName then
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r " .. YELLOW .. "Sellable|r", YELLOW .. "send to " .. ns.MailName(to) .. "|r")
	else
		tooltip:AddDoubleLine(PURPLE .. "MatBroker|r " .. YELLOW .. "Sellable|r", YELLOW .. "sell on the AH|r")
	end
end

local function addMatLines(tooltip, id)
	local price, source, t = ns.Price(id)
	tooltip:AddDoubleLine(PURPLE .. "MatBroker|r", price and (ns.Money(price) .. GREY .. " (" .. source .. (t and (", " .. ns.Age(t)) or "") .. ")|r") or (GREY .. "no price yet|r"))
end

local function addSkillLine(tooltip, info)
	local need, have = ns.SkillFor(info.ilvl or 0), ns.EnchantingSkill()
	if have and need and have < need then
		tooltip:AddLine(RED .. string.format("Needs Enchanting %d to disenchant (you have %d).", need, have) .. "|r")
	end
end

-- Gear: your own disenchant results when there are any (Disenchant.lua),
-- otherwise one estimate line from the vanilla tables.
local function addItemLines(tooltip, link)
	local info, bracket, value, maxBuy, _, missing = ns.EvaluateItem(link)
	if ns.AddDELines(tooltip, link) then
		if info and bracket then addSkillLine(tooltip, info) end
		return
	end
	if not bracket then return end

	tooltip:AddLine(" ")
	if value then
		tooltip:AddDoubleLine(PURPLE .. "Disenchant|r estimate (none logged yet)", ns.Money(value), 1, 1, 1, 1, 1, 1)
		tooltip:AddDoubleLine(GREEN .. string.format("Buy for up to (%g%% profit)", ns.db.margin * 100) .. "|r", ns.Money(maxBuy), 1, 1, 1, 1, 1, 1)
		if info.sellPrice > value then
			tooltip:AddLine(GREY .. "Vendor price " .. ns.Money(info.sellPrice) .. GREY .. " beats disenchanting.|r")
		end
	else
		tooltip:AddLine(PURPLE .. "Disenchant:|r " .. GREY .. "missing prices for " .. #missing .. " mat(s). Scan the AH with /mb scan.|r")
	end
	addSkillLine(tooltip, info)
end

local function onItem(tooltip, data)
	if not ns.db or not ns.db.tooltip then return end
	if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
	local link
	if tooltip.GetItem then link = select(2, tooltip:GetItem()) end
	if not link and data and data.id then link = data.id end
	if not link then return end

	local id = tonumber(tostring(link):match("item:(%d+)")) or tonumber(link)
	if ns.db.crates ~= false and ns.AddCrateLines(tooltip, data) then return end
	if id and ns.TRACKED[id] then addRouteLines(tooltip, id) else addWhiteLines(tooltip, id, link) end
	if id and ns.IS_MAT[id] then
		addMatLines(tooltip, id)
	else
		addItemLines(tooltip, link)
	end
end

if TooltipDataProcessor and Enum.TooltipDataType then
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, onItem)
else
	GameTooltip:HookScript("OnTooltipSetItem", function(tt) onItem(tt) end)
	ItemRefTooltip:HookScript("OnTooltipSetItem", function(tt) onItem(tt) end)
end
