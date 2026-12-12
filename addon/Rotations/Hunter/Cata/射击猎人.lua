local data = {
	LastLoot = 0;
	Lastski = 0;
	looted = {};
	LastSkilled = {};
}
local enemies = {};
local AntiAFKTime = 0;
local j = {
	ArcaneShot = {id = 3044, name = GetSpellInfo(3044)},
	RaptorStrike = {id = 2973, name = GetSpellInfo(2973)},
}
local AntiAFKTime = 0
local m = {
	settingsfile = "射击猎人.xml",
	{type = "title", text = "|cffe71d36射击|r |cff37ff8b猎人|r 作者:|cff51d6ff君莫笑|r 版本:|cff51d6ffV.68|r"},
	{type = "separator"},
	{type = "title", text = "|cffFFFF00基 础 选 项 ［ 鼠标滚轮上下滚动 |cffff3c3c调整数值|r ］"},
	{type = "separator"},
	{
		type = "entry",
		text = "\124T" .. select(3, GetSpellInfo(6603)) .. ":24:24\124t 自动目标切换",
		enabled = true,
		key = "autotarget"
	},
	{type = "entry", text = ni.spell.icon(75, 24, 24) .. " 自动开始攻击", enabled = true, key = "autoattack"},
	{
		type = "entry",
		text = "龙樱守护 |cffff3c3c" .. "|r·法力值高于百分比",
		value = 85,
		min = 60,
		max = 95,
		step = 1,
		width = 35,
		key = "dragon"
	},
	{
		type = "entry",
		text = "毒蛇守护 |cffff3c3c" .. "|r·法力值低于百分比",
		value = 15,
		min = 15,
		max = 30,
		step = 1,
		width = 35,
		key = "viper"
	},
	{type = "separator"},
	{
		type = "entry",
		text = "|cffFFFF00开启|r·|cffe71d36关闭|r - |cff8aff5b自动|r·|cff0acdff拾取物品·采集|r",
		enabled = true,
		key = "autoloot"
	},
	{type = "entry", text = " |cff8aff5b智能|cffFFFF00跟随模式|r·|cffe71d36主动进入战斗|r", enabled = true, key = "follow"},
	{type = "entry", text = "（本地）|cffff3366调试|r Debug 遇到问题 打开查看技能调试过程", enabled = false, key = "Debug"},
	{type = "separator"},
	{type = "title", text = "|cff00C957 保 护 相 关 选 项"},
	{type = "separator"},
	{
		type = "entry",
		text = " |cffff3c3c" ..  " 假死 |r·生命值低于百分比或有仇恨在身",
		enabled = true,
		value = 30,
		min = 25,
		max = 50,
		step = 1,
		width = 35,
		key = "feign"
	},
	{
		type = "entry",
		text = "威慑 |cffff3c3c |r·生命值低于百分比",
		enabled = true,
		value = 25,
		min = 25,
		max = 50,
		step = 1,
		width = 35,
		key = "deterrence"
	},
	{
		type = "entry",
		text = "使用|cffff3c3c治疗石|r·生命值低于百分比",
		enabled = true,
		value = 30,
		min = 25,
		max = 50,
		step = 1,
		width = 35,
		key = "healthstoneuse"
	},
	{
		type = "entry",
		text = "使用|cffff3c3c治疗药水|r·生命值低于百分比",
		enabled = true,
		value = 30,
		min = 25,
		max = 50,
		step = 1,
		width = 35,
		key = "healpotionuse"
	},
	{
		type = "entry",
		text = "使用|cffff3c3c魔法药水|r·生命值低于百分比",
		enabled = true,
		value = 30,
		min = 25,
		max = 50,
		step = 1,
		width = 35,
		key = "manapotionuse"
	},
	{type = "entry", text = " 获取当前区域ID", enabled = false, value = 10, key = "printzone"},
	{type = "separator"},
	{type = "page", number = 1, text = "|cffEE4000战 斗 循 环 选 项"},
	{type = "separator"},
	{
		type = "entry",
		text = ni.spell.icon(34490, 24, 24) .. "|cffff3c3c沉默射击|r·自动检测并打断周围目标施法",
		enabled = true,
		key = "autointerrupt"
	},
	{
		type = "entry",
		text = "恐吓野兽 |cffff3c3c |r·智能检测周围野兽目标并恐吓",
		enabled = false,
		key = "scare"
	},
	{type = "page", number = 2, text = "|cffFFFF00宠 物 控 制 选 项"},
	{type = "separator"},
	{
		type = "entry",
		text = ni.spell.icon(883) .. " 宠物 |cffff3c3c攻击|r/|cff888888待命|r·设置宠物为被动",
		enabled = true,
		key = "petcontrol"
	},
	{
		type = "entry",
		text = "治疗宠物 |cffff3c3c |r·宠物生命值低于百分比",
		enabled = true,
		value = 75,
		min = 50,
		max = 75,
		step = 1,
		width = 35,
		key = "mendpet"
	},
	{
		type = "entry",
		text = "主人的呼唤 |cffff3c3c |r·打断施法/保护主人",
		enabled = true,
		key = "intimidation"
	},
	{type = "entry", text = "喂养宠物 ·自动喂养宠物食物 保持快乐值", enabled = false, key = "autofeed"},
	{type = "entry", text = ni.spell.icon(433) .. " 食物ID", value = 0, width = 70, key = "foodid"}
}

local function GetSetting(name)
	for _, v in ipairs(m) do
		if v.type == "entry" and v.key ~= nil and v.key == name then
			return v.value, v.enabled
		end
		if v.type == "dropdown" and v.key ~= nil and v.key == name then
			for _, v2 in pairs(v.menu) do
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

local function InRange(tar)
	local melee = IsSpellInRange(GetSpellInfo(2973), tar) == 1
	local ranged = IsSpellInRange(GetSpellInfo(3044), tar) == 1
	if not melee and ranged then
		return true
	end
	return false
end
local function PetInRange(tar)
	if UnitExists("pet") and UnitExists(tar) then
		if ni.unit.distance("pet", tar) < 1 and IsPetAttackActive() then
			return true
		end
	end
	return false
end
local function flc(spell, tar)
	if ni.player.isfacing(tar, 145) and ni.player.los(tar) and IsSpellInRange(spell, tar) == 1 then
		ni.spell.cast(spell, tar)
		ni.debug.log(spell)
		return true
	end
	return false
end
local function av(spell, tar)
	if ni.spell.available(spell) and ni.spell.valid(tar, spell, true, true) then
		return true
	end
	return false
end
local function OnLoad()
	ni.GUI.AddFrame("射击·猎人", m)
end
local function OnUnLoad()
	ni.GUI.DestroyFrame("射击·猎人")
end


local r = {
	"奥术射击",
	"猛禽一击",
	"自动拾取",
}

local a = {
	["自动拾取"] = function()
		local _, enabled = GetSetting("autoloot")
		if
			not enabled or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") or ni.player.iscasting() or
				ni.player.ischanneling() or
				IsMounted()
			then
			return false
		else
			if enabled then
				for k, v in pairs(ni.objects) do
					if ni.unit.ismoving("player") then
						data.LastLoot = 0;
						dada.Lastski = 0;
					end
					if type(k) ~= "function" and (type(k) == "string" and type(v) == "table") then
						if
							v:exists() and v:distance() < 2.2 and ni.unit.islootable(k) and UnitIsDeadOrGhost(k) and
								not ni.player.ismoving() and
								not ni.player.islooting() and
								(not data.looted[k] or GetTime() - data.looted[k] > 60) and
								GetTime() - data.LastLoot > 0.5
							then
							ni.player.interact(k)
							data.LastLoot = GetTime()
							data.looted[k] = GetTime()
							return true
						elseif
						--[[ (data.isEngineering() and ni.unit.creaturetype(k) == 9 and v:exists() and v:distance() < 2.2 and UnitIsDeadOrGhost(k) and not data.containsMachine(ni.unit.id(k))) or
								(data.isSkinning() and ni.unit.isskinnable(k)) and v:exists() and v:distance() < 2.2 and UnitIsDeadOrGhost(k) and ]]
									not ni.player.ismoving() and
									not ni.unit.islootable(k) and
									(not data.LastSkilled[k] or GetTime() - data.LastSkilled[k] > 5) and
									GetTime() - data.Lastski > 1.8
							then
							ni.player.interact(k)
							data.LastSkilled[k] = GetTime()
							data.Lastski = GetTime()
							return true
						elseif
							--[[ ((data.isHerbalism() or data.isMining()) and v.type == 5) and v:exists() and v:distance() < 2.2 and ]]
								not ni.player.ismoving() and
								not ni.unit.islootable(k) and
								(not data.LastSkilled[k] or GetTime() - data.LastSkilled[k] > 5) and
								GetTime() - data.Lastski > 1.8
							then
							ni.player.interact(k)
							data.LastSkilled[k] = GetTime()
							data.Lastski = GetTime()
							return true
						end
					end
				end
			end
		end
	end,
	-----------------------------------
	["奥术射击"] = function()
		local e, v = GetSetting("dragon")
		if (GetCombatRating(25) < 500 or ni.player.ismoving()) and 
		InRange("target") and 
		av(j.ArcaneShot.name, "target") and
		flc(j.ArcaneShot.name, "target") 
		then
			ni.spell.cast(j.ArcaneShot.name, "target")
			return true
		end
	end,
	-----------------------------------
	["猛禽一击"] = function()
		local RSid = ni.spell.id(GetSpellInfo(2973)) or j.RaptorStrike.id
		if not IsCurrentSpell(RSid) and 
		av(j.RaptorStrike.name, "target") and
		flc(j.RaptorStrike.name, "target") 
		then
			ni.spell.cast(j.RaptorStrike.name, "target")
			return true
		end
	end,
	-----------------------------------
}

ni.bootstrap.profile("射击猎人", r, a, OnLoad, OnUnLoad)