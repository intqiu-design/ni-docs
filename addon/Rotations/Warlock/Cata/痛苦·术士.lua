--说明 AOE键控制 腐蚀之种 播种
local data = ni.utils.require("data");

local enemies = {};
--local build = select(4, GetBuildInfo());
local level = UnitLevel("player");
local itemicon = function(itemid)
	return "\124T" .. GetItemIcon(itemid) .. ":24:24\124t ";
end
local networkLatency = select(3, GetNetStats()) / 1000;
local delaySpells = {};
local EquipT10s = data.checkforSet(data.warlock.itemsetT10, 4);
local reCorrup = false;
local reCorrupList = {};
if data then
	local AntiAFKTime = 0;
	local items = {
		settingsfile = "痛苦·术士.xml",
		{type = "title", text = "|cff9b5de5痛苦|r·|cff826aed术士|r 作者:|cff51d6ff君莫笑|r 版本:|cff51d6ffV.62|r"},
		{type = "separator"},
		{type = "title", text = "|cffFFFF00选 项 面 板［ 鼠标滚轮上下滚动 |cffff3c3c调整数值|r ］"},
		{type = "separator"},
		{
			type = "dropdown",
			menu = {
				{selected = false, value = 1, text = "恶魔皮肤"},
				{selected = false, value = 2, text = "魔甲术"},
				{selected = true, value = 3, text = "邪甲术"}
			},
			key = "skins"
		},
		{
			type = "entry",
			text = itemicon(6265) .. "|cffbd4ef9灵魂碎片|r·背包存货数量",
			value = 10,
			min = 0,
			max = 30,
			key = "soulshards"
		},
		{type = "entry", text = itemicon(36895) .. "|cffbd4ef9灵魂石|r·自动绑定·制造灵魂石", enabled = false, key = "灵魂石"},
		{
			type = "dropdown",
			menu = {
				{selected = true, value = 1, text = "焦点"},
				{selected = false, value = 2, text = "治疗"},
				{selected = false, value = 3, text = "自己"}
			},
			key = "soulstarget"
		},
		{type = "entry", text = itemicon(5512) .. "|cff44cf6c治疗石|r·自动制造治疗石", enabled = false, key = "治疗石"},
		{type = "entry", text = ni.spell.icon(19647) .. " |cff51d6ff法术封锁|r·自动打断当前目标施法", enabled = false, key = "打断"},
		{type = "separator"},
		{
			type = "entry",
			text = "|cffFFFF00开启|r·|cffe71d36关闭|r - |cff8aff5b自动|r·|cff0acdff拾取物品·采集|r",
			enabled = true,
			key = "autoloot"
		},
		{type = "entry", text = " |cff8aff5b智能|cffFFFF00跟随模式|r·|cffe71d36主动进入战斗|r", enabled = true, key = "follow"},
		{type = "entry", text = "（本地）|cffff3c3c调试|r Debug 遇到问题，请打开|cffff3c3c调试|r", enabled = false, key = "调试"},
		{type = "separator"},
		{type = "entry", text = "|cff00C957保 护 技 能 选 项"},
		{type = "separator"},
		{
			type = "entry",
			text = ni.spell.icon(47860) .. " |cffcaff8a死亡缠绕|r·|cff39d05c治疗自己|r·|cffd90816生命值|r低于百分比",
			enabled = true,
			value = 47,
			key = "死亡缠绕"
		},
		{
			type = "entry",
			text = itemicon(5512) .. "使用 |cff44cf6c治疗石|r·|cffd90816生命值|r低于百分比",
			enabled = true,
			value = 50,
			min = 25,
			max = 60,
			key = "使用治疗石"
		},
		{
			type = "entry",
			text = itemicon(33447) .. "使用 |cffff3c3c治疗药水|r·|cffd90816生命值|r低于百分比",
			enabled = true,
			value = 40,
			min = 25,
			max = 60,
			key = "使用红药"
		},
		{
			type = "entry",
			text = itemicon(33448) .. "使用 |cff51d6ff魔法药水|r·|cff51d6ef法力值|r低于百分比",
			enabled = true,
			value = 30,
			min = 25,
			max = 60,
			key = "使用蓝药"
		},
		{type = "entry", text = "吸取生命" .. "开启·关闭 吸取生命值", enabled = true, value = 80, width = 35, key = "DrainLife"},
		{type = "entry", text = "鬼影缠身", tooltip = "延续鬼影缠身DEBUFF的时间区间：\n(时间越大断掉的几率越小) 单位：秒\n 默认DEBUFF时间在 1.2秒-至>0.1秒这个区间补上鬼影缠身！",value = 1.2, min = 1,max = 1.8, step = 0.1, width = 35, key = "hauntTI"},
		{type = "separator"},
		{type = "entry", text = "|cff95f900输 出 技 能 选 项"},
		{type = "separator"},
		{
			type = "entry",
			text = "施放·|cffbd4ef9".."skills.SeedofCorruption.name".."|r·敌人数量",
			enabled = true,
			value = 3,
			min = 2,
			max = 10,
			width = 35,
			key = "SeedofCorruption"
		},
		{type = "entry", text = ni.spell.icon(47897) .. " 施放·|cffbd4ef9暗影烈焰|r·当面前有敌人", enabled = false, key = "暗影烈焰"},
		{
			type = "entry",
			text = ni.spell.icon(18647) .. " 自动·|cffbd4ef9放逐术|r·智能检测:|cff9b5de5恶魔|r·|cff51d6ef元素|r",
			enabled = false,key = "放逐术"},
		{type = "entry", text = ni.spell.icon(6215) .. " |cffbd4ef9恐惧|r·智能控制被心控的队友", enabled = true, key = "控制"},
		{type = "separator"},
		{type = "title", text = "|cffFFFF00宠 物 召 唤 选 择|r"},
		{
			type = "dropdown",
			menu = {
				{selected = true, value = 688, text = "|cffbc00dd" .. GetSpellInfo(688) .. "|r"},
				{selected = false, value = 697, text = "|cffbe00e8" .. GetSpellInfo(697) .. "|r"},
				{selected = false, value = 712, text = "|cffa100f2" .. GetSpellInfo(712) .. "|r"},
				{selected = false, value = 691, text = "|cff8900f2" .. GetSpellInfo(691) .. "|r"},
				{selected = false, value = 0, text = "|cffFF0303无"}
			},
			key = "召唤宠物"
		}
	}
	local function GetSetting(name)
		for k, v in ipairs(items) do
			if v.type == "entry" and v.key ~= nil and v.key == name then
				return v.value, v.enabled
			end
			if v.type == "dropdown" and v.key ~= nil and v.key == name then
				for k2, v2 in pairs(v.menu) do
					if v2.selected then
						return v2.value
					end
				end
			end
			if v.type == "input" and v.key ~= nil and v.key == name then
				return v.value
			end
		end
	end
	local function RegisterEvent(eventName, callback)
		local frame = CreateFrame("Frame")

		frame:RegisterEvent(eventName)
		frame:SetScript(
			"OnEvent",
			function(self, event, ...)
				callback(event, ...)
			end
		)
	end
	-- function by each events
	local function SpellCastSucceeded(spell)
		RegisterEvent(
			"UNIT_SPELLCAST_SUCCEEDED",
			function(event, unit, castGUID, spellID)
				if unit == "player" and castGUID == spell then
					delaySpells[spell] = true
				end
			end
		)
		RegisterEvent(
			"UNIT_SPELLCAST_FAILED",
			function(event, unit, castGUID, spellID)
				if unit == "player" and castGUID == spell then
					delaySpells[spell] = false
				end
			end
		)
	end
	local function DelayCast(spell)
		local distance = ni.unit.exists("target") and ni.unit.distance("player","target") or nil;
		local HauntRenew = distance / 40 + ni.spell.casttime(spell) + networkLatency + (distance - 1.5) / (30 - 1.5) * GetSetting("hauntTI") + ni.vars.latency / 100 + 0.1
		SpellCastSucceeded(spell)

		if not ni.unit.ismoving("player") then
			if delaySpells[spell] then
				return HauntRenew
			else
				return 0
			end
		else
			return 0
		end
	end
	local function OnLoad()
		ni.GUI.AddFrame("痛苦·术士", items)
	end
	local function OnUnLoad()
		ni.GUI.DestroyFrame("痛苦·术士")
	end

	local queue = {
		
	}
	local abilities = {
		
	}
	ni.bootstrap.profile("痛苦·术士", queue, abilities, OnLoad, OnUnLoad)
end