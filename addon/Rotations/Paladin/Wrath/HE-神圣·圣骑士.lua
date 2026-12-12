local data = ni.utils.require("data")
local skills = ni.utils.require("skills")
local he = ni.utils.require("he")
local build = select(4, GetBuildInfo())
if build == 30300 and data and skills then
	local AntiAFKTime = 0
	local lastLootScan = 0
	local lastEnemyScan, enemyCount = 0, 0
	local enemies = {}
	local ally = {}
	local syncHL, syncFL, syncHS
	local outcombattime = 0
	local isEnabled = {
		["autoseal"] = true,
		["autoblessing"] = false,
		["autoaura"] = false,
		["autotarget"] = true,
		["autoattack"] = true,
		["Unchained"] = true,
		[skills.HolyLight.name] = true,
		["HolyLightBuff"] = true,
		[skills.FlashofLight.name] = false,
		[skills.HolyShock.name] = true,
		[skills.Cleanse.name] = true,
		[skills.DivineIllumination.name] = false,
		[skills.AvengingWrath.name] = false,
		[skills.LayonHands.name] = true,
		[skills.HandofSacrifice.name] = false,
		[skills.HandofSalvation.name] = false,
		[skills.HandofFreedom.name] = false,
		[skills.HandofProtection.name] = false,
		[skills.InfusionofLight.name] = false,
		[skills.HammerofJustice.name] = false,
		[skills.AuraMastery.name] = false,
		[skills.DivineShield.name] = false,
		[skills.DivineSacrifice.name] = false,
		["controlmem"] = true,
		["LFGAutoAccept"] = false,
		["Debug"] = false,
	}

	local getValueToCast = {
		[skills.HolyLight.name] = 0.95,
		[skills.FlashofLight.name] = 80,
		[skills.HolyShock.name] = 90,
		[skills.DivineIllumination.name] = 50,
		[skills.AvengingWrath.name] = 50,
		[skills.HandofSacrifice.name] = 50,
		[skills.LayonHands.name] = 30,
		[skills.HandofProtection.name] = 30,
		[skills.HammerofJustice.name] = 60,
		[skills.AuraMastery.name] = 35,
		[skills.DivineShield.name] = 30,
		[skills.DivineSacrifice.name] = 35,
		["DShpsave"] = 60,
		["delaytime"] = 0.12,
	}
	local ValueToStop = {
		["Instability"] = 7,
	}

	local menus = {
		[skills.BeaconofLight.name] = "main_tank",
		[skills.SacredShield.name] = "main_tank",
		["Seal"] = skills.SealofWisdom,
		["Blessing"] = skills.BlessingofWisdom,
		["Aura"] = skills.ConcentrationAura,
	}

	local function GUICallback(key, item_type, value)
		if item_type == "enabled" then
			isEnabled[key] = value
		elseif item_type == "value" then
			getValueToCast[key] = value
		elseif item_type == "input" then
			inputs[key] = value
		elseif item_type == "menu" then
			menus[key] = value
		end
	end

	local items = {
		settingsfile = "HE-神圣·圣骑士.json",
		callback = GUICallback,
		{
			type = "title",
			text = "|cffececec神圣|r·|cfffab2ea圣骑士|r 作者:|cff51d6ff君莫笑|r 版本:|cff51d6ffV.68|r",
		},
		{ type = "separator" },
		{
			type = "page",
			number = 1,
			text = "|cffFFFF00基 本 配 置 选 项 ［ 鼠标滚轮上下滚动 调整数值 ］",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "|cffef2d56自动圣印|r |cfff6f930开启/关闭",
			enabled = isEnabled["autoseal"],
			key = "autoseal",
		},
		{
			type = "dropdown",
			menu = {
				{
					selected = (menus["Seal"] == skills.SealofCorruption),
					value = skills.SealofCorruption,
					text = "|cffffff3f腐蚀圣印|r |cffff3c3c部落",
				},
				{
					selected = (menus["Seal"] == skills.SealofVengeance),
					value = skills.SealofVengeance,
					text = "|cffffff3f复仇圣印|r |cffece8ef联盟",
				},
				{
					selected = (menus["Seal"] == skills.SealofLight),
					value = skills.SealofLight,
					text = "|cff8aff5b光明圣印|r",
				},
				{
					selected = (menus["Seal"] == skills.SealofRighteousness),
					value = skills.SealofRighteousness,
					text = "|cffececec正义圣印|r",
				},
				{
					selected = (menus["Seal"] == skills.SealofWisdom),
					value = skills.SealofWisdom,
					text = "|cff7fe1ff智慧圣印|r",
				},
				{
					selected = (menus["Seal"] == skills.SealofJustice),
					value = skills.SealofJustice,
					text = "|cffffd751公正圣印|r",
				},
			},
			key = "Seal",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "|cffef2d56自动祝福|r |cfff6f930开启/关闭",
			enabled = isEnabled["autoblessing"],
			key = "autoblessing",
		},
		{
			type = "dropdown",
			menu = {
				--{ selected = (menus["Blessing"] == skills.GreaterBlessingofSanctuary), value = skills.GreaterBlessingofSanctuary, text = "|cffaf68ff强效庇护祝福|r" },
				{
					selected = (menus["Blessing"] == skills.GreaterBlessingofKings),
					value = skills.GreaterBlessingofKings,
					text = "|cffffa43c强效王者祝福|r",
				},
				{
					selected = (menus["Blessing"] == skills.GreaterBlessingofMight),
					value = skills.GreaterBlessingofMight,
					text = "|cffffe84f强效力量祝福|r",
				},
				{
					selected = (menus["Blessing"] == skills.GreaterBlessingofWisdom),
					value = skills.GreaterBlessingofWisdom,
					text = "|cff41d3ff强效智慧祝福|r",
				},
				--{ selected = (menus["Blessing"] == skills.BlessingofSanctuary), value = skills.BlessingofSanctuary, text = "|cffaf68ff庇护祝福|r" },
				{
					selected = (menus["Blessing"] == skills.BlessingofKings),
					value = skills.BlessingofKings,
					text = "|cffffa43c王者祝福|r",
				},
				{
					selected = (menus["Blessing"] == skills.BlessingofMight),
					value = skills.BlessingofMight,
					text = "|cffffe84f力量祝福|r",
				},
				{
					selected = (menus["Blessing"] == skills.BlessingofWisdom),
					value = skills.BlessingofWisdom,
					text = "|cff41d3ff智慧祝福|r",
				},
			},
			key = "Blessing",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "|cffef2d56自动光环|r |cfff6f930开启/关闭",
			enabled = isEnabled["autoaura"],
			key = "autoaura",
		},
		{
			type = "dropdown",
			menu = {
				{
					selected = (menus["Aura"] == skills.DevotionAura),
					value = skills.DevotionAura,
					text = "|cffffcb47虔诚光环|r",
				},
				{
					selected = (menus["Aura"] == skills.RetributionAura),
					value = skills.RetributionAura,
					text = "|cffd5c9df惩戒光环|r",
				},
				{
					selected = (menus["Aura"] == skills.ConcentrationAura),
					value = skills.ConcentrationAura,
					text = "|cff44cf6c专注光环|r",
				},
				{
					selected = (menus["Aura"] == skills.ShadowResistanceAura),
					value = skills.ShadowResistanceAura,
					text = "|cffaa55ff暗影抗性光环|r",
				},
				{
					selected = (menus["Aura"] == skills.FrostResistanceAura),
					value = skills.FrostResistanceAura,
					text = "|cff9cf6f6冰霜抗性光环|r",
				},
				{
					selected = (menus["Aura"] == skills.FireResistanceAura),
					value = skills.FireResistanceAura,
					text = "|cffff3c3c火焰抗性光环|r",
				},
				{
					selected = (menus["Aura"] == skills.CrusaderAura),
					value = skills.CrusaderAura,
					text = "|cffffa43c十字军光环|r",
				},
			},
			key = "Aura",
		},
		{ type = "separator" },
		{ type = "title", text = "|cffff00ff<<- 圣光道标 ->>" },
		{
			type = "dropdown",
			menu = {
				{ selected = (menus[skills.BeaconofLight.name] == "main_tank"), value = "main_tank", text = "主坦" },
				{ selected = (menus[skills.BeaconofLight.name] == "off_tank"), value = "off_tank", text = "副坦" },
				{ selected = (menus[skills.BeaconofLight.name] == "focus"), value = "focus", text = "焦点" },
				{ selected = (menus[skills.BeaconofLight.name] == "player"), value = "player", text = "自己" },
			},
			key = skills.BeaconofLight.name,
		},
		{ type = "title", text = "|cffff00ff<<- 圣洁护盾 ->>" },
		{
			type = "dropdown",
			menu = {
				{ selected = (menus[skills.SacredShield.name] == "main_tank"), value = "main_tank", text = "主坦" },
				{ selected = (menus[skills.SacredShield.name] == "off_tank"), value = "off_tank", text = "副坦" },
				{ selected = (menus[skills.SacredShield.name] == "focus"), value = "focus", text = "焦点" },
				{ selected = (menus[skills.SacredShield.name] == "player"), value = "player", text = "自己" },
			},
			key = skills.SacredShield.name,
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "\124T"
				.. GetItemIcon(36892)
				.. ":20:20\124t 使用 |cff44cf6c治疗石|r |cffff3c3c生命值|r低于百分比",
			enabled = true,
			value = 30,
			width = 35,
			min = 20,
			max = 50,
			key = "hstones",
		},
		{
			type = "entry",
			text = "\124T"
				.. GetItemIcon(33447)
				.. ":20:20\124t 使用 |cffff3c3c生命药水|r |cffff3c3c生命值|r低于百分比",
			enabled = false,
			value = 30,
			width = 35,
			min = 20,
			max = 50,
			key = "hpotions",
		},
		{
			type = "entry",
			text = "\124T"
				.. GetItemIcon(33448)
				.. ":20:20\124t 使用 |cff3185fc法力药水|r |cff3185fc法力值|r低于百分比",
			enabled = true,
			value = 30,
			width = 35,
			min = 20,
			max = 50,
			key = "mpotions",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "\124T" .. select(3, GetSpellInfo(34500)) .. ":20:20\124t 自动选择目标",
			enabled = isEnabled["autotarget"],
			key = "autotarget",
		},
		{
			type = "entry",
			text = "\124T" .. select(3, GetSpellInfo(6603)) .. ":20:20\124t 自动攻击目标",
			enabled = isEnabled["autoattack"],
			key = "autoattack",
		},
		{
			type = "entry",
			text = skills.Cleanse.iconname
				.. " |cffaa55ff驱散|r |cff00a878中毒|r·|cffba274a疾病|r·|cff3185fc魔法|r",
			enabled = isEnabled[skills.Cleanse.name],
			key = skills.Cleanse.name,
		},
		{
			type = "entry",
			text = " 使用 |cff51d6ff制裁之锤|r · |cffff3c3c优先控制队友",
			enabled = isEnabled[skills.HammerofJustice.name],
			key = skills.HammerofJustice.name,
		},
		{
			type = "entry",
			text = skills.HammerofJustice.icon
				.. " 使用 |cff51d6ff制裁之锤|r |cffff3c3c打断|r周围目标施法 x%",
			value = getValueToCast[skills.HammerofJustice.name],
			width = 35,
			min = 0,
			max = 95,
			key = skills.HammerofJustice.name,
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "|cffFFFF00开启|r·|cffe71d36关闭|r - |cff8aff5b自动|r·|cff0acdff拾取物品·采集|r",
			enabled = true,
			key = "autoloot",
		},
		{
			type = "entry",
			text = " |cff8aff5b智能|cffFFFF00跟随模式|r·|cffe71d36主动进入战斗|r",
			enabled = true,
			key = "follow",
		},
		{
			type = "entry",
			text = "|cff0acdff自动接受|r·|cffff3c3c地下城副本|r 匹配",
			enabled = isEnabled["LFGAutoAccept"],
			key = "LFGAutoAccept",
		},
		{
			type = "entry",
			text = "（本地）|cffff3366调试|r Debug 遇到问题 请打开|cffff3c3c调试|r",
			enabled = isEnabled["Debug"],
			key = "Debug",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = "|cff44bbff脱离战斗后 继续治疗\n队友|cffff3c3c生命值|r低于设置百分比",
			enabled = true,
			value = 80,
			width = 35,
			min = 60,
			max = 99,
			key = "OutCombatHeal",
		},
		{ type = "page", number = 2, text = "|cff00C957治 疗 技 能 选 项" },
		{ type = "separator" },
		{
			type = "entry",
			text = skills.HolyShock.icon
				.. "|cff7fe1ff"
				.. skills.HolyShock.name
				.. "|r·队友|cffff3c3c生命值|r低于百分比",
			enabled = isEnabled[skills.HolyShock.name],
			value = getValueToCast[skills.HolyShock.name],
			width = 35,
			min = 65,
			max = 100,
			key = skills.HolyShock.name,
		},
		{
			type = "entry",
			text = skills.FlashofLight.icon
				.. "|cff7fe1ff"
				.. skills.FlashofLight.name
				.. "|r·队友|cffff3c3c生命值|r低于百分比",
			enabled = isEnabled[skills.FlashofLight.name],
			value = getValueToCast[skills.FlashofLight.name],
			width = 35,
			min = 65,
			max = 100,
			key = skills.FlashofLight.name,
		},
		{
			type = "entry",
			text = "|cff7fe1ff"
				.. skills.FlashofLight.name
				.. "|r·|cffff00ff速发"
				.. "|r·天赋 "
				.. skills.InfusionofLight.icon
				.. "|cffff00ff"
				.. skills.InfusionofLight.name
				.. "|r",
			enabled = isEnabled[skills.InfusionofLight.name],
			key = skills.InfusionofLight.name,
		},
		{
			type = "entry",
			text = skills.HolyLight.icon
				.. "|cff7fe1ff"
				.. skills.HolyLight.name
				.. "|r·损失|cffff3c3c生命值|r x 百分比",
			enabled = isEnabled[skills.HolyLight.name],
			value = getValueToCast[skills.HolyLight.name],
			width = 50,
			min = 0.50,
			max = 1.00,
			step = 0.01,
			key = skills.HolyLight.name,
		},
		{
			type = "entry",
			text = "保持·|cff7fe1ff" .. skills.HolyLight.name .. "|r·|cffff3c3c强化效果|r",
			enabled = isEnabled["HolyLightBuff"],
			key = "HolyLightBuff",
		},
		{
			type = "entry",
			text = skills.LayonHands.icon
				.. "|cff7fe1ff"
				.. skills.LayonHands.name
				.. "|r·队友|cffff3c3c生命值|r低于百分比",
			enabled = isEnabled[skills.LayonHands.name],
			value = getValueToCast[skills.LayonHands.name],
			width = 35,
			min = 25,
			max = 50,
			key = skills.LayonHands.name,
		},
		{
			type = "entry",
			text = skills.DivineIllumination.icon
				.. "|cff7fe1ff"
				.. skills.DivineIllumination.name
				.. "|r·节能施法·成员的|cffff3c3c平均生命值|r低于百分比",
			enabled = isEnabled[skills.DivineIllumination.name],
			value = getValueToCast[skills.DivineIllumination.name],
			width = 35,
			min = 35,
			max = 80,
			key = skills.DivineIllumination.name,
		},
		{
			type = "entry",
			text = "|cff7fe1ff"
				.. skills.DivineIllumination.name
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		{
			type = "entry",
			text = skills.AvengingWrath.icon
				.. "|cff7fe1ff"
				.. skills.AvengingWrath.name
				.. "|r·治疗加成·成员的|cffff3c3c平均生命值|r低于百分比",
			enabled = isEnabled[skills.AvengingWrath.name],
			value = getValueToCast[skills.AvengingWrath.name],
			width = 35,
			min = 35,
			max = 80,
			key = skills.AvengingWrath.name,
		},
		{
			type = "entry",
			text = "|cff7fe1ff"
				.. skills.AvengingWrath.name
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		--{type = "entry",text = skills.AuraMastery.icon.."|cff7fe1ff"..skills.AuraMastery.name.."|r·需要天赋·成员的|cffff3c3c平均生命值|r低于百分比",enabled = isEnabled[skills.AuraMastery.name],value = getValueToCast[skills.AuraMastery.name],width = 35, min = 25, max = 90, key = skills.AuraMastery.name},
		{ type = "separator" },
		{ type = "title", text = "|cff00C957其 他 重 要 保 护 技 能 说 明" },
		{ type = "separator" },
		{
			type = "entry",
			text = skills.HandofSalvation.icon
				.. "|cff7fe1ff"
				.. skills.HandofSalvation.name
				.. "|r·队友仇恨值过高",
			enabled = isEnabled[skills.HandofSalvation.name],
			key = skills.HandofSalvation.name,
		},
		{
			type = "entry",
			text = skills.HandofFreedom.icon
				.. "|cff7fe1ff"
				.. skills.HandofFreedom.name
				.. "|r·队友被限制移动",
			enabled = isEnabled[skills.HandofFreedom.name],
			key = skills.HandofFreedom.name,
		},
		{
			type = "entry",
			text = skills.DivineShield.icon
				.. "|cffc24094"
				.. skills.DivineShield.name
				.. "|r·自身|cffff3c3c生命值|r低于百分比",
			enabled = isEnabled[skills.DivineShield.name],
			value = getValueToCast[skills.DivineShield.name],
			width = 35,
			min = 25,
			max = 50,
			key = skills.DivineShield.name,
		},
		{
			type = "entry",
			text = "|cffc24094"
				.. skills.DivineShield.name
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		{
			type = "entry",
			text = skills.HandofSacrifice.icon
				.. "|cffc24040"
				.. skills.HandofSacrifice.name
				.. "坦克·队友|cffff3c3c生命值|r低于百分比",
			enabled = isEnabled[skills.HandofSacrifice.name],
			value = getValueToCast[skills.HandofSacrifice.name],
			width = 35,
			min = 30,
			max = 50,
			key = skills.HandofSacrifice.name,
		},
		{
			type = "entry",
			text = "|cffc24040"
				.. skills.HandofSacrifice.name
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		{
			type = "entry",
			text = skills.HandofProtection.icon
				.. "|cff85c240"
				.. skills.HandofProtection.name
				.. "|r·非坦克 无自保 布衣队友",
			enabled = isEnabled[skills.HandofProtection.name],
			value = getValueToCast[skills.HandofProtection.name],
			width = 35,
			min = 25,
			max = 50,
			key = skills.HandofProtection.name,
		},
		{
			type = "entry",
			text = "|cff85c240"
				.. skills.HandofProtection.name
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		{ type = "separator" },
		{
			type = "entry",
			text = ni.spell.icon(69762) .. "·狂咒 - |cffff3c3c[停手]|r - 立即",
			enabled = isEnabled["Unchained"],
			key = "Unchained",
		},
		{
			type = "entry",
			text = ni.spell.icon(69766) .. "·动荡 - |cffff3c3c[停手]|r 层数",
			value = ValueToStop["Instability"],
			width = 35,
			min = 0,
			max = 7,
			key = "Instability",
		},
		{
			type = "entry",
			text = skills.DivineSacrifice.icon
				.. "|cffdb46cc"
				.. skills.DivineSacrifice.name
				.. "|r·成员的|cffff3c3c平均生命值|r低于百分比",
			enabled = isEnabled[skills.DivineSacrifice.name],
			value = getValueToCast[skills.DivineSacrifice.name],
			width = 35,
			min = 25,
			max = 90,
			key = skills.AuraMastery.name,
		},
		{
			type = "entry",
			text = "|cffdb46cc神圣牺牲|r "
				.. skills.DivineSacrifice.icon
				.. "自身|cffff3c3c生命值|r高于百分比 >>",
			value = getValueToCast["DShpsave"],
			width = 35,
			min = 60,
			max = 99,
			key = "DShpsave",
		},
		{
			type = "entry",
			text = "|cffdb46cc"
				.. skills.DivineSacrifice.iconname
				.. "|r·建议创建手动宏 - |cffff3c3c[默认:团手动]|r",
		},
		{ type = "entry", text = skills.AuraMastery.iconname .. "·建议创建手动宏 - |cffff3c3c[请手动]|r" },
		{ type = "separator" },
		{
			type = "entry",
			text = "微调延迟 轻度避免技能重复释放",
			value = getValueToCast["delaytime"],
			width = 45,
			min = 0.08,
			max = 2.22,
			step = 0.02,
			key = "delaytime",
		},
		{ type = "separator" },
	}
	local settingIndex = {}
	for _, v in ipairs(items) do
		if type(v) == "table" and v.key ~= nil then
			settingIndex[v.key] = v
		end
	end
	local function GetSetting(name)
		local v = settingIndex[name]
		if not v then
			return
		end
		if v.type == "entry" then
			return v.value, v.enabled
		elseif v.type == "input" then
			return v.value
		elseif v.type == "dropdown" then
			for _, v2 in pairs(v.menu) do
				if v2.selected then
					return v2.value
				end
			end
		end
	end
	--check spell is available.
	local function usable(spellid, stutter)
		if tonumber(spellid) == nil then
			spellid = ni.spell.id(spellid)
		end
		local result = false
		if spellid == nil or spellid == 0 then
			return false
		end
		local spellName = GetSpellInfo(spellid)
		if
			not ni.player.isstunned()
			and not ni.player.issilenced()
			and ni.spell.available(spellid, stutter)
			and IsUsableSpell(spellName)
		then
			result = true
		end
		return result
	end
	--check spell is valid.
	local function valid(spellid, target, facing, los, friendly)
		return ni.spell.valid(target, spellid, facing, los, friendly)
	end
	--local delay spells table
	local delaySpells = {}
	--func reg events.
	local castFrame = CreateFrame("Frame")
	castFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	castFrame:RegisterEvent("UNIT_SPELLCAST_FAILED")
	castFrame:SetScript("OnEvent", function(self, event, unit, arg2, arg3)
		if unit ~= "player" then
			return
		end
		-- 3.3.5: (unit, spellID)          → arg2 是 spellID
		-- 4.x+ : (unit, castGUID, spellID) → arg3 是 spellID
		local spellID = arg3 or arg2
		if type(spellID) ~= "number" then
			return
		end
		delaySpells[spellID] = (event == "UNIT_SPELLCAST_SUCCEEDED")
	end)
	-- Delay Cast (Custom)
	local function DelayCast(spell)
		local spellid = ni.spell.id(spell)
		local cast_time = ni.spell.casttime(spell)
		local tftime = getValueToCast["delaytime"]
		if ni.unit.ismoving("player") then
			return 0
		end
		if ally.lightGrace and spell == skills.HolyLight.name and ni.player.buff(31834) then
			tftime = tftime - 0.495
		end
		if delaySpells[spellid] then
			return cast_time + tftime
		end
		return 0
	end

	local function GetGroupMemberHealth()
		local results = { { unit = "player", hp = ni.player.hp() } }
		local m = ni.members.inrange("player", 40)
		local sum, n = 0, 0
		for _, v in ipairs(m) do
			local hp = v:hp()
			table.insert(results, { unit = v.unit, hp = hp })
			sum = sum + hp
			n = n + 1
		end
		table.sort(results, function(a, b)
			return a.hp < b.hp
		end)
		ally.avg = n > 0 and sum / n or 100
		return results
	end
	-- 驱散共享状态：自己优先 + 1s 滞后
	local dispelTarget, dispelDetectedAt = nil, 0
	local function FindDispelTarget(spellid, types)
		-- 自己优先
		if
			ni.healing.candispel("player")
			and ni.unit.debufftype("player", types)
			and not data.doNotDissipateIt("player")
			and valid(spellid, "player", false, false, true)
		then
			return "player"
		end
		for _, member in ipairs(ni.members) do
			if
				ni.healing.candispel(member.unit)
				and ni.unit.debufftype(member.unit, types)
				and not data.doNotDissipateIt(member.unit)
				and valid(spellid, member.unit, false, false, true)
			then
				return member.unit
			end
		end
	end

	local function TryDispel()
		if not isEnabled[skills.Cleanse.name] then
			return false
		end
		local hasCleanse = IsSpellKnown(skills.Cleanse.id)
		local spellid = hasCleanse and skills.Cleanse.id or 1152
		if not usable(spellid) then
			dispelTarget = nil
			return false
		end
		local types = hasCleanse and "Magic|Disease|Poison" or "Disease|Poison"
		local target = FindDispelTarget(spellid, types)
		if not target then
			dispelTarget = nil
			return false
		end
		-- 首次检测到 / 目标切换：只记录时间，不立即驱散
		if target ~= dispelTarget then
			dispelTarget = target
			dispelDetectedAt = GetTime()
			return false
		end
		-- 检测后滞后 1s 才施放
		if GetTime() - dispelDetectedAt < 0.5 then
			return false
		end
		if ni.spell.cast(spellid, target) then
			dispelTarget = nil
			return true
		end
		-- 施法失败（如 GCD 未好）：1s 后重试，避免逐帧刷施法
		dispelDetectedAt = GetTime()
		return false
	end
	local function getRFrank()
		for i = 1, GetNumTalents(2) do
			local tname, _, _, _, rank = GetTalentInfo(2, i)
			if tname == GetSpellInfo(20468) and rank > 0 then
				return rank
			end
		end
	end
	local lfgFrame -- LFG 弹窗 Frame
	local function OnLoad()
		lfgFrame = CreateFrame("Frame")
		lfgFrame:RegisterEvent("LFG_PROPOSAL_SHOW")
		lfgFrame:SetScript("OnEvent", function()
			if isEnabled["LFGAutoAccept"] then
				ni.functions.callprotected("AcceptProposal")
			end
		end)
		ni.GUI.AddFrame("HE-神圣·圣骑士", items)
	end
	local function OnUnload()
		if lfgFrame then
			lfgFrame:UnregisterAllEvents()
			lfgFrame:SetScript("OnEvent", nil)
			lfgFrame = nil
		end
		ni.GUI.DestroyFrame("HE-神圣·圣骑士")
	end

	local queue = {
		"cache",
		"驱毒术-艾卓-尼鲁布", --高优先级
		"自动拾取",
		"暂停",
		"目标",
		"攻击",
		"审判",
		"治疗道具",
		"种族",
		"圣印-光环-祝福",
		"圣疗术-圣盾术",
		"保护之手",
		"神启",
		"牺牲之手",
		"复仇之怒",
		"冰冠堡垒",
		"圣光道标-圣洁护盾",
		"圣光术-神圣震击-圣光闪现",
		"自由之手",
		"清洁术-驱散",
		"拯救之手-队友",
		"制裁之锤",
		"神圣恳求",
		"输出",
	}

	local abilities = {
		["cache"] = function()
			local infusionRank = select(5, GetTalentInfo(1, 24)) or 0
			local lightGraceRank = select(5, GetTalentInfo(1, 17)) or 0
			-- example call func
			local resting = ni.player.buff(GetSpellInfo(43183))
				or ni.player.buff(GetSpellInfo(1133))
				or ni.player.buff(GetSpellInfo(435))
			local delayprint
			if delayprint == nil then
				delayprint = 0
			end
			local Members = GetGroupMemberHealth()
			ally.savior, ally.saviorhp, ally.adema, ally.ademahp = nil, 100, nil, 100
			-- 圣光灌注1-24 天赋
			if ally.infusion == nil then
				ally.infusion = false
				if infusionRank > 0 then
					ally.infusion = true
				end
			end
			-- 光之优雅1-17 圣光术 -0.5s
			if ally.lightGrace == nil then
				ally.lightGrace = false
				if lightGraceRank > 0 then
					ally.lightGrace = true
				end
			end
			if #Members > 0 then
				ally.unit = Members[1].unit
				ally.hp = Members[1].hp
				ally.hpless = UnitHealthMax(Members[1].unit) - UnitHealth(Members[1].unit)
				ally.mainTank, ally.offTank = ni.tanks()
				-- ally.avg = ni.members.average()
				if #Members > 1 then
					ally.savior, ally.saviorhp, ally.saviorhpless = Members[2].unit, Members[2].hp, UnitHealthMax(Members[2].unit) - UnitHealth(Members[2].unit)
				end
				if #Members > 2 then
					ally.adema, ally.ademahp, ally.ademahpless = Members[3].unit, Members[3].hp, UnitHealthMax(Members[3].unit) - UnitHealth(Members[3].unit)
				end
				-- print hp most lower 's unit and health percent
				if GetTime() - delayprint > 1 then
					ni.debug.print("Most Low HP #" .. 1 .. ": " .. Members[1].unit .. ": " .. Members[1].hp)
					if ally.savior then
						ni.debug.print("The Savior Unit #" .. 2 .. ": " .. ally.savior)
					end
					if ally.adema then
						ni.debug.print("The Savior Unit #" .. 3 .. ": " .. ally.adema)
					end
					delayprint = GetTime()
				end
			end
			-- 神圣恳求期间 治疗血量同步
			syncHL = ni.player.buff(skills.DivinePlea.id)
					and ((100 - getValueToCast[skills.HolyLight.name]) / 2 + getValueToCast[skills.HolyLight.name])
				or getValueToCast[skills.HolyLight.name]
			syncFL = ni.player.buff(skills.DivinePlea.id)
					and ((100 - getValueToCast[skills.FlashofLight.name]) / 2 + getValueToCast[skills.FlashofLight.name])
				or getValueToCast[skills.FlashofLight.name]
			syncHS = ni.player.buff(skills.DivinePlea.id)
					and ((100 - getValueToCast[skills.HolyShock.name]) / 2 + getValueToCast[skills.HolyShock.name])
				or getValueToCast[skills.HolyShock.name]
			-- 神圣恳求 非战斗使用
			if resting then
				return true
			end
			if
				not ni.unit.incombat("player")
				and ni.player.power() <= 75
				and not ni.player.buff(skills.DivinePlea.id)
				and usable(skills.DivinePlea.id)
			then
				if GetTime() - outcombattime > 3 then
					outcombattime = GetTime()
					return ni.spell.cast(skills.DivinePlea.id)
				end
			end
			--暂停 ni.player.debuffstacks(69766) == 7 动荡 69762 狂咒
			if
				(ni.unit.debuff("player", 69762) and ValueToStop["Instability"] == 0)
				or (ValueToStop["Instability"] > 0 and ni.unit.debuffstacks("player", 69766) >= ValueToStop["Instability"])
				or (isEnabled["Unchained"] and ni.unit.debuff("player", 69762))
			then
				return true
			end
		end,
		----------------------------------- 自动拾取 -----------------------------------
		["自动拾取"] = function()
			local _, enabled = GetSetting("autoloot")
			if
				not enabled
				or ni.unit.incombat("player")
				or UnitIsDeadOrGhost("player")
				or ni.player.iscasting()
				or ni.player.ischanneling()
				or IsMounted()
			then
				return false
			else
				if enabled then
					if GetTime() - lastLootScan < 0.3 then
						return false
					end
					lastLootScan = GetTime()
					if ni.unit.ismoving("player") then
						data.LastLoot = 0
						data.Lastski = 0
					end
					for k, v in pairs(ni.objects) do
						if type(k) ~= "function" and (type(k) == "string" and type(v) == "table") then
							if
								v:exists()
								and v:distance() < 2.2
								and ni.unit.islootable(k)
								and UnitIsDeadOrGhost(k)
								and not ni.player.ismoving()
								and not ni.player.islooting()
								and (not data.looted[k] or GetTime() - data.looted[k] > 60)
								and GetTime() - data.LastLoot > 0.5
							then
								ni.player.interact(k)
								data.LastLoot = GetTime()
								data.looted[k] = GetTime()
								return true
							elseif
								(
									data.isEngineering()
									and ni.unit.creaturetype(k) == 9
									and v:exists()
									and v:distance() < 2.2
									and UnitIsDeadOrGhost(k)
									and not data.containsMachine(ni.unit.id(k))
								)
								or (data.isSkinning() and ni.unit.isskinnable(k))
									and v:exists()
									and v:distance() < 2.2
									and UnitIsDeadOrGhost(k)
									and not ni.player.ismoving()
									and not ni.unit.islootable(k)
									and (not data.LastSkilled[k] or GetTime() - data.LastSkilled[k] > 5)
									and GetTime() - data.Lastski > 1.8
							then
								ni.player.interact(k)
								data.LastSkilled[k] = GetTime()
								data.Lastski = GetTime()
								return true
							elseif
								((data.isHerbalism() or data.isMining()) and v.type == 5)
								and v:exists()
								and v:distance() < 2.2
								and not ni.player.ismoving()
								and not ni.unit.islootable(k)
								and (not data.LastSkilled[k] or GetTime() - data.LastSkilled[k] > 5)
								and GetTime() - data.Lastski > 1.8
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
		----------------------------------- 暂停 -----------------------------------
		["暂停"] = function()
			ni.vars.debug = select(2, GetSetting("Debug"))
			local rf = select(5, GetTalentInfo(2, 7)) or 0
			local selectedAura = menus["Aura"]
			-- 主动取消神圣牺牲光环，避开承受伤害
			if ni.player.buff(64205) then
				for i = 1, 40 do
					local _, _, _, _, _, _, _, u, _, _, s = UnitBuff("player", i)
					if u == "player" and s == 64205 then
						CancelUnitBuff("player", i)
						break
					end
				end
			end
			-- 防离线
			if GetTime() - AntiAFKTime > 80 then
				ni.utils.resetlasthardwareaction()
				AntiAFKTime = GetTime()
			end
			if
				IsMounted()
				and not ni.player.buff(skills.CrusaderAura.id)
				and not UnitIsDeadOrGhost("player")
				and not ni.spell.gcd()
			then
				ni.spell.cast(skills.CrusaderAura.id)
			end
			if
				not IsMounted()
				and ni.player.buff(skills.CrusaderAura.id)
				and not ni.player.buff(selectedAura.name)
				and not UnitIsDeadOrGhost("player")
				and ni.unit.id("boss1") ~= 36789
				and not ni.spell.gcd()
			then
				ni.spell.cast(selectedAura.name)
			end
			--脱离战斗治疗通行：
			local value, enabled = GetSetting("OutCombatHeal")
			if enabled then
				if
					(
						ally.hp < value
						and not ni.player.iscasting()
						and not ni.player.ischanneling()
						and not UnitIsDeadOrGhost("player")
						and not ni.player.buff(GetSpellInfo(46755))
						and not ni.player.buff(GetSpellInfo(1133))
						and not ni.player.buff(GetSpellInfo(435))
						and ni.player.debuffstacks(69766) < 5
					) or (select(2, GetSetting("follow")) and ni.vars.combat.combating)
				then
					if ally.hp < syncHL * 0.8 and IsSpellKnown(20216) and usable(20216) and not ni.spell.gcd() then
						ni.spell.cast(20216)
					end
					return false
				end
			end
			-- 正义之怒 天赋减伤
			if
				rf > 0
				and not ni.player.buff(skills.RighteousFury.id)
				and not UnitIsDeadOrGhost("player")
				and not ni.player.iscasting()
				and not ni.player.ischanneling()
				and not IsMounted()
				and not ni.spell.gcd()
			then
				ni.spell.cast(skills.RighteousFury.id)
			end
			if data.UniPause() or data.StopNi() or data.PlayerDebuffs() then
				local racials = {
					["人人为己"] = { ids = { 59752 } }, -- 人类，清昏迷/恐惧/混乱
					["亡灵意志"] = { ids = { 7744 } }, -- 亡灵，被控解控
				}
				-- 辅助函数：从 ids 列表中找到第一个可施放的技能ID
				local function readyId(ids)
					for _, id in ipairs(ids) do
						if ni.spell.available(id) then
							return id
						end
					end
					return nil
				end

				-- 辅助函数：检查是否有对应 buff（用于去重）
				local function hasBuff(ids)
					for _, id in ipairs(ids) do
						if ni.player.buff(id) then
							return true
						end
					end
					return false
				end
				-- 人人为己：昏迷/恐惧/混乱时触发（自施）
				-- 恐惧检测复用 data.forsaken（其 forsdebuff 列表含恐惧类debuff ID）
				local survivalId = readyId(racials["人人为己"].ids)
				if
					survivalId
					and not hasBuff(racials["人人为己"].ids)
					and (
						ni.unit.isstunned("player") -- 昏迷
						or ni.unit.isfeared("player") -- 恐惧
						or data.forsaken("player") -- 被控
						or ni.player.isconfused()
					) -- 混乱
				then
					ni.spell.cast(survivalId)
					return true
				end
				-- 亡灵意志：被控时自动解控（45秒共享CD防抖已在 data.forsaken 中隐含处理）
				if readyId(racials["亡灵意志"].ids) and not hasBuff(racials["亡灵意志"].ids) then
					if data.forsaken("player") then
						ni.spell.cast(readyId(racials["亡灵意志"].ids))
						return true
					end
				end
				return true
			end
		end,
		----------------------------------- 目标 -----------------------------------Niyakskhoun
		["目标"] = function()
			local retarget
			if retarget == nil then
				retarget = 0
			end
			local tank, offtank = ally.mainTank, ally.offTank
			local pt
			if ni.unit.exists("target") then
				pt = UnitGUID("target")
			end
			local ft = (ni.unit.exists(tank.unit) and ni.objects[tank.unit]:target())
				or (ni.unit.exists("focus") and UnitGUID("focustarget"))
				or nil
			if GetTime() - lastEnemyScan > 0.3 then
				enemyCount = data.EnemiesAround(30)
				lastEnemyScan = GetTime()
			end
			if isEnabled["autotarget"] and ni.unit.incombat("player") and enemyCount > 0 then
				if
					ni.unit.exists("focus")
					and ni.unit.exists("focustarget")
					and not UnitIsFriend("player", "focustarget")
					and not UnitIsDeadOrGhost("focustarget")
					and UnitCanAttack("player", "focustarget")
				then
					if not ni.unit.exists("target") and GetTime() - retarget > 3 then
						ni.player.runtext("/target focustarget")
						retarget = GetTime()
						return true
					else
						if
							(
								not UnitCanAttack("player", "target")
								or UnitIsFriend("player", "target")
								or UnitIsDeadOrGhost("target")
							)
							and (ft and ft ~= pt)
							and ni.unit.exists("focustarget")
							and GetTime() - retarget > 3
						then
							ni.player.runtext("/target focustarget")
							retarget = GetTime()
							return true
						end
					end
				end
				if ni.unit.exists("target") then
					if
						(
							not UnitCanAttack("player", "target")
							or UnitIsFriend("player", "target")
							or UnitIsDeadOrGhost("target")
						)
						and (ft and ft ~= pt)
						and ni.unit.exists("focustarget")
						and GetTime() - retarget > 3
					then
						ni.player.runtext("/targetenemy")
						retarget = GetTime()
						return true
					end
				end
				if
					ni.unit.incombat("player")
					and ((ni.unit.exists("target") and UnitIsDeadOrGhost("target")) or (ni.unit.exists("target") and UnitIsFriend(
						"player",
						"target"
					)) or not UnitCanAttack("player", "target") or not ni.unit.exists("target"))
					and GetTime() - retarget > 3
				then
					ni.player.runtext("/targetenemy")
					retarget = GetTime()
					return true
				end
			end
			--自动攻击
			if isEnabled["autoattack"] and ni.unit.incombat("player") then
				if
					ni.unit.exists("target")
					and UnitCanAttack("player", "target")
					and not UnitIsDeadOrGhost("target")
					and not IsCurrentSpell(skills.AutoAttack.id)
				then
					ni.spell.cast(skills.AutoAttack.id)
					return true
				end
			end
		end,
		----------------------------------- 治疗石 -----------------------------------
		["治疗道具"] = function()
			local valuehs, enabledhs = GetSetting("hstones")
			local valuehp, enabledhp = GetSetting("hpotions")
			local valuemp, enabledmp = GetSetting("mpotions")
			local hp = ni.player.hp()
			for i = 1, #data.hstones do
				if
					enabledhs
					and hp < valuehs
					and ni.player.hasitem(data.hstones[i])
					and ni.player.itemcd(data.hstones[i]) <= 0
				then
					ni.player.useitem(data.hstones[i])
					return true
				end
			end

			local hp = ni.player.hp()
			for i = 1, #data.hpotions do
				local hplevel = select(5, GetItemInfo(data.hpotions[i]))
				if
					enabledhp
					and hp < valuehp
					and ni.player.hasitem(data.hpotions[i])
					and ni.player.itemcd(data.hpotions[i]) <= 0
					and hplevel <= UnitLevel("player")
				then
					ni.player.useitem(data.hpotions[i])
					return true
				end
			end

			local pw = ni.player.power()
			for i = 1, #data.mpotions do
				local mplevel = select(5, GetItemInfo(data.mpotions[i]))
				if
					enabledmp
					and pw < valuemp
					and ni.player.hasitem(data.mpotions[i])
					and ni.player.itemcd(data.mpotions[i]) <= 0
					and mplevel <= UnitLevel("player")
				then
					ni.player.useitem(data.mpotions[i])
					return true
				end
			end
		end,
		----------------------------------- 种族技能 -----------------------------------
		["种族"] = function()
			if IsMounted() or UnitIsDeadOrGhost("player") then
				return false
			end
			if
				ni.vars.combat.cd
				and ni.player.slotcastable(13)
				and ni.player.slotcd(13) == 0
				and data.CDsaverTTD("target")
			then
				if ni.player.hp() < 75 then
					ni.player.useinventoryitem(13)
					return true
				end
			end
			if
				ni.vars.combat.cd
				and ni.player.slotcastable(14)
				and ni.player.slotcd(14) == 0
				and data.CDsaverTTD("target")
			then
				if ni.player.hp() < 75 then
					ni.player.useinventoryitem(14)
					return true
				end
			end
			-- 部落种族技能
			-- ids = 多个版本时按顺序尝试，取第一个可用；单个版本用 id
			local hracial = {
				["亡灵意志"] = { ids = { 7744 } }, -- 亡灵，被控解控
				["血性狂怒"] = { ids = { 33697, 20572, 33702 } }, -- 兽人，分职业版本
				["野蛮咆哮"] = { ids = { 26297 } }, -- 巨魔
				["奥术洪流"] = { ids = { 28730 } }, -- 血精灵，AOE沉默+回蓝
				["战争践踏"] = { ids = { 20549 } }, -- 牛头人，AOE击晕
			}
			-- 联盟种族技能
			local alracial = {
				["石像形态"] = { ids = { 20594 } }, -- 矮人，清毒/病/流血
				["人人为己"] = { ids = { 59752 } }, -- 人类，清昏迷/恐惧/混乱
				["纳鲁的赐福"] = { ids = { 28880, 59542 } }, -- 德莱尼，给低血量队友回血
			}

			-- 辅助函数：从 ids 列表中找到第一个可施放的技能ID
			local function readyId(ids)
				for _, id in ipairs(ids) do
					if ni.spell.available(id) then
						return id
					end
				end
				return nil
			end

			-- 辅助函数：检查是否有对应 buff（用于去重）
			local function hasBuff(ids)
				for _, id in ipairs(ids) do
					if ni.player.buff(id) then
						return true
					end
				end
				return false
			end

			-- === 部落技能 ===

			-- 亡灵意志：被控时自动解控（45秒共享CD防抖已在 data.forsaken 中隐含处理）
			if
				data.forsaken("player")
				and readyId(hracial["亡灵意志"].ids)
				and not hasBuff(hracial["亡灵意志"].ids)
			then
				ni.spell.cast(readyId(hracial["亡灵意志"].ids))
				return true
			end

			-- 血性狂怒：CD模式或打Boss时触发（自施，有target才施放避免空放）
			local bloodFuryId = readyId(hracial["血性狂怒"].ids)
			if
				bloodFuryId
				and not hasBuff(hracial["血性狂怒"].ids)
				and (ni.vars.combat.cd or ni.unit.isboss("target"))
				and ni.unit.exists("target")
				and UnitCanAttack("player", "target") == 1
			then
				ni.spell.cast(bloodFuryId)
				return true
			end

			-- 野蛮咆哮：同血性狂怒条件（自施）
			local berserkingId = readyId(hracial["野蛮咆哮"].ids)
			if
				berserkingId
				and not hasBuff(hracial["野蛮咆哮"].ids)
				and (ni.vars.combat.cd or ni.unit.isboss("target"))
				and ni.unit.exists("target")
				and UnitCanAttack("player", "target") == 1
			then
				ni.spell.cast(berserkingId)
				return true
			end

			-- 奥术洪流：AOE沉默+回蓝，优先用于打断施法中的敌人
			-- 检查周围8码范围内是否有可打断的施法目标
			local arcaneTorrentId = readyId(hracial["奥术洪流"].ids)
			if arcaneTorrentId and not hasBuff(hracial["奥术洪流"].ids) then
				local enemies8 = ni.player.enemiesinrange(8)
				for _, e in ipairs(enemies8) do
					if UnitCanAttack("player", e.guid) == 1 and ni.spell.shouldinterrupt(e.guid) then
						ni.spell.cast(arcaneTorrentId)
						return true
					end
				end
				if ni.player.power() < 50 then
					ni.spell.cast(arcaneTorrentId)
					return true
				end
			end

			-- 战争践踏：优先用于打断施法中的敌人，hp<30%时自施AOE击晕
			local warStompId = readyId(hracial["战争践踏"].ids)
			if warStompId and ni.unit.exists("target") and UnitCanAttack("player", "target") == 1 then
				local enemies8 = ni.player.enemiesinrange(8)
				for _, e in ipairs(enemies8) do
					if ni.spell.shouldinterrupt(e.guid) then
						ni.spell.cast(warStompId)
						return true
					end
				end
				if #enemies8 >= 2 and ni.player.hp() < 30 then
					ni.spell.cast(warStompId)
					return true
				end
			end

			-- === 联盟技能 ===

			-- 石像形态：自身有中毒/疾病/流血 debuff 时触发（+护甲=hp<30%时自施）
			local stoneformId = readyId(alracial["石像形态"].ids)
			if
				stoneformId
				and not hasBuff(alracial["石像形态"].ids)
				and (ni.unit.debufftype("player", "Poison|Disease|Bleeding") or ni.player.hp() < 30)
			then
				ni.spell.cast(stoneformId)
				return true
			end

			-- 纳鲁的赐福：给HP<40%的队友回血
			local naaruGiftId = readyId(alracial["纳鲁的赐福"].ids)
			if naaruGiftId and not ni.player.buff(20216) and ni.spell.cd(skills.LayonHands.id) then
				for i = 1, #ni.members do
					local m = ni.members[i]
					if ni.unit.hp(m.unit) < 40 and ni.spell.valid(m.unit, naaruGiftId, false, true, true) then
						ni.spell.cast(naaruGiftId, m.unit)
						return true
					end
				end
			end
		end,
		----------------------------------- 光环's -----------------------------------
		["圣印-光环-祝福"] = function()
			local selectedSeal = menus["Seal"]
			local selectedAura = menus["Aura"]
			local selectedBlessing = menus["Blessing"]
			--圣印
			if
				isEnabled["autoseal"]
				and not IsMounted()
				and usable(selectedSeal.id)
				and not ni.player.buff(selectedSeal.id)
			then
				ni.spell.cast(selectedSeal.name)
				return true
			end
			--光环
			if
				isEnabled["autoaura"]
				and not IsMounted()
				and usable(selectedAura.name)
				and not ni.player.buff(selectedAura.name)
			then
				ni.spell.cast(selectedAura.name)
				return true
			end
			--祝福
			if isEnabled["autoblessing"] and not IsMounted() and selectedBlessing.id == skills.BlessingofWisdom.id then
				if
					usable(selectedBlessing.id)
					and not ni.player.buff(selectedBlessing.id)
					and not ni.player.buff(skills.GreaterBlessingofWisdom.id)
					and IsUsableSpell(selectedBlessing.name)
				then
					if not ni.unit.buff("player", GetSpellInfo(10491)) then
						ni.spell.cast(selectedBlessing.name, "player")
						return true
					end
				end
			elseif
				isEnabled["autoblessing"]
				and not IsMounted()
				and selectedBlessing.id == skills.BlessingofMight.id
			then
				if
					usable(selectedBlessing.id)
					and not ni.player.buff(selectedBlessing.id)
					and not ni.player.buff(skills.GreaterBlessingofMight.id)
					and IsUsableSpell(selectedBlessing.name)
				then
					if not ni.unit.buff("player", GetSpellInfo(6673)) then
						ni.spell.cast(selectedBlessing.name, "player")
						return true
					end
				end
			elseif
				isEnabled["autoblessing"]
				and not IsMounted()
				and usable(selectedBlessing.id)
				and not ni.player.buff(selectedBlessing.id)
				and IsUsableSpell(selectedBlessing.name)
			then
				ni.spell.cast(selectedBlessing.name, "player")
				return true
			end
		end,
		----------------------------------- 冰冠堡垒 -----------------------------------
		["冰冠堡垒"] = function()
			if ni.unit.exists("boss1") then
				if ni.unit.id("boss1") == 36789 and ni.unit.hp("boss1") < 100 then
					local BofLBoss, _, _, _, _, _, BofLBoss_time = ni.unit.buff("boss1", 53563, "player")
					local BofLSelf, _, _, _, _, _, BofLSelf_time = ni.unit.buff("player", 53563, "player")
					local SCBoss, _, _, _, _, _, SCBoss_time = ni.unit.buff("boss1", 53601, "player")
					local SelfSCBoss = ni.unit.buff("boss1", 53601)
					if not ni.player.buff(54153) or ni.player.buffremaining(54153) < 3 then
						if
							ni.unit.exists("target")
							and data.ValidUsable(20271, "target")
							and data.FacingLosCast(GetSpellInfo(20271), "target")
						then
							return true
						end
					end
					-- 道标 -> 踏梦者瓦莉瑟瑞娅--
					if
						not BofLSelf
						and (not BofLBoss or (BofLBoss and BofLBoss_time - GetTime() < 2))
						and usable(53563)
						and valid(53563, "boss1", false, true, true)
					then
						ni.spell.cast(53563, "boss1")
						return true
					end
					-- 圣洁护盾 -> 踏梦者瓦莉瑟瑞娅--
					if
						(not SelfSCBoss or (SCBoss and SCBoss_time - GetTime() < 2))
						and usable(53601)
						and valid(53601, "boss1", false, true, true)
					then
						ni.spell.cast(53601, "boss1")
						return true
					end
					--圣光术
					if
						not ni.player.ismoving()
						and not BofLBoss
						and ally.hpless < he.get(48782, ally.unit) * getValueToCast[skills.HolyLight.name]
						and usable(48782)
						and valid(48782, "boss1", false, true, true)
					then
						ni.spell.cast(48782, "boss1")
						return true
					else
						if
							BofLBoss
							and not ni.player.ismoving()
							and usable(48782)
							and valid(48782, ally.savior, false, true, true)
						then
							ni.spell.cast(48782, ally.savior)
							return true
						end
					end
				end
			end
		end,
		----------------------------------- 圣光道标-圣洁护盾 -----------------------------------
		["圣光道标-圣洁护盾"] = function()
			local mainTank, offTank = ally.mainTank, ally.offTank
			local selection = {
				["main_tank"] = mainTank.unit,
				["off_tank"] = offTank.unit,
				["focus"] = "focus",
				["player"] = "player",
			}
			local target = selection[menus[skills.BeaconofLight.name]]
			if
				usable(skills.BeaconofLight.id)
				and ni.unit.exists(target)
				and valid(skills.BeaconofLight.id, target, false, true, true)
				and UnitLevel(target) >= 29
				and (
					not ni.unit.buff(target, skills.BeaconofLight.id, "player")
					or ni.unit.buffremaining(target, skills.BeaconofLight.id, "player") < 3
				)
			then
				return ni.spell.cast(skills.BeaconofLight.id, target)
			end
			--圣洁护盾
			local target = selection[menus[skills.SacredShield.name]]
			if
				usable(skills.SacredShield.id)
				and ni.unit.exists(target)
				and valid(skills.SacredShield.id, target, false, true, true)
				and UnitLevel(target) >= 29
				and (
					not ni.unit.buff(target, skills.SacredShield.id, "EXACT")
					or ni.unit.buffremaining(target, skills.SacredShield.id, "EXACT") < 3
				)
			then
				return ni.spell.cast(skills.SacredShield.name, target)
			end
		end,
		----------------------------------- 光环掌握 -----------------------------------
		["光环掌握"] = function()
			local nameTalent, icon, tier, column, currRank, maxRank = GetTalentInfo(1, 6)
			if isEnabled[skills.AuraMastery.name] then
				if
					currRank == 1
					and ni.unit.incombat("player")
					and ally.avg <= getValueToCast[skills.AuraMastery.name]
					and usable(skills.AuraMastery.id)
				then
					ni.spell.cast(skills.AuraMastery.id)
				end
			end
		end,
		----------------------------------- 神圣牺牲 -----------------------------------
		["神圣牺牲"] = function()
			local nameTalent, icon, tier, column, currRank, maxRank = GetTalentInfo(2, 6)
			if isEnabled[skills.DivineSacrifice.name] and data.youInInstance() and not data.youInRaid() then
				if
					ni.unit.incombat("player")
					and currRank == 1
					and (ni.player.hp() > getValueToCast["DShpsave"] or ni.player.buff(642))
					and (ally.avg <= getValueToCast[skills.DivineSacrifice.name] * 1.2 and ni.player.buff(642))
					and usable(skills.DivineSacrifice.id)
				then
					ni.spell.cast(skills.DivineSacrifice.id)
					return true
				end
			end
		end,
		----------------------------------- 神启 -----------------------------------
		["神启"] = function()
			if
				ni.unit.incombat("player")
				and ally.avg <= getValueToCast[skills.DivineIllumination.name]
				and usable(skills.DivineIllumination.id)
			then
				ni.spell.cast(skills.DivineIllumination.id)
			end
		end,
		----------------------------------- 圣疗术 -----------------------------------
		["圣疗术-圣盾术"] = function()
			--圣疗术
			if
				isEnabled[skills.LayonHands.name]
				and ally.hp <= getValueToCast[skills.LayonHands.name]
				--data.ishealer(ally.unit) and
				and usable(skills.LayonHands.id)
				and ni.unit.incombat("player")
				and not ni.unit.debuff(ally.unit, 25771)
			then
				if ni.player.iscasting() then
					ni.spell.stopcasting()
				end
				ni.spell.cast(skills.LayonHands.id, ally.unit)
				return true
			end
			--圣盾术
			if isEnabled[skills.DivineShield.name] and data.youInInstance() and not data.youInRaid() then
				if
					ni.unit.incombat("player")
					and ni.player.hp() <= getValueToCast[skills.DivineShield.name]
					and usable(skills.DivineShield.id)
					and not ni.player.debuff(25771)
				then
					ni.spell.cast(skills.DivineShield.id)
				end
			end
		end,
		----------------------------------- 复仇之怒 -----------------------------------
		["复仇之怒"] = function()
			if
				ni.unit.incombat("player")
				and data.youInInstance()
				and not data.youInRaid()
				and ally.avg <= getValueToCast[skills.AvengingWrath.name]
				and usable(skills.AvengingWrath.id)
			then
				ni.spell.cast(skills.AvengingWrath.id)
			end
		end,
		----------------------------------- 神圣恳求 -----------------------------------
		["神圣恳求"] = function()
			if ni.unit.exists("boss1") and ni.unit.id("boss1") == 36789 then
				return false
			end
			if
				ni.vars.combat.started
				and ni.player.power() <= 35
				and not ni.player.buff(skills.DivinePlea.id)
				and usable(skills.DivinePlea.id)
				and ally.unit
				and ally.hp > getValueToCast[skills.FlashofLight.name]
			then
				return ni.spell.cast(skills.DivinePlea.id)
			end
		end,
		----------------------------------- 圣光术 -----------------------------------
		["圣光术-神圣震击-圣光闪现"] = function()
			--圣光术
			if isEnabled[skills.HolyLight.name] then
				local castSpell = function(t)
					if
						UnitExists(t)
						and usable(skills.HolyLight.id)
						and not ni.unit.ismoving("player")
						and not ni.unit.buff(t, skills.BeaconofLight.id, "player")
						and valid(skills.HolyLight.id, t, false, true, true)
					then
						ni.spell.delaycast(skills.HolyLight.id, t, DelayCast(skills.HolyLight.name))
						return true
					end
				end
				if
					isEnabled["HolyLightBuff"]
					and ally.lightGrace
					and (not ni.player.buff(31834) or ni.player.buffremaining(31834) < 3)
				then
					if ni.unit.buff(ally.unit, skills.BeaconofLight.id, "player") then
						return castSpell(ally.savior)
					else
						return castSpell(ally.unit)
					end
				end
				if ally.hpless > he.get(skills.HolyLight.id, ally.unit) * getValueToCast[skills.HolyLight.name] then
					if ni.unit.buff(ally.unit, skills.BeaconofLight.id, "player") then
						return castSpell(ally.savior)
					else
						return castSpell(ally.unit)
					end
				end
			end
			--神圣震击
			if isEnabled[skills.HolyShock.name] and not ni.player.buff(54149) and not ni.player.buff(20216) then
				local castSpell = function(target)
					if
						UnitExists(target)
						and usable(skills.HolyShock.id)
						and not ni.unit.buff(target, skills.BeaconofLight.id, "player")
						and valid(skills.HolyShock.id, target, false, true, true)
					then
						ni.spell.cast(skills.HolyShock.id, target)
						return true
					end
				end
				if ally.hp <= syncHS then
					if ni.unit.buff(ally.unit, skills.BeaconofLight.id, "player") then
						return castSpell(ally.savior) or castSpell(ally.unit)
					else
						return castSpell(ally.unit) or castSpell(ally.savior)
					end
				end
			end
			--圣光闪现
			if ni.player.buff(20216) then
				return
			end
			local castSpell = function(target)
				if
					UnitExists(target)
					and usable(skills.FlashofLight.id)
					and not ni.unit.ismoving("player")
					and not ni.unit.buff(target, skills.BeaconofLight.id, "player")
					and valid(skills.FlashofLight.id, target, false, true, true)
					and (
						not ni.unit.buff(target, skills.HandofProtection.id, "player")
						or ni.unit.buffremaining(target, skills.HandofProtection.id, "player") < 2
					)
				then
					return ni.spell.delaycast(skills.FlashofLight.id, target, DelayCast(skills.FlashofLight.name))
				end
			end
			--圣光闪现 速发 天赋：圣光灌注 只打速发,无buff不施放
			if isEnabled[skills.InfusionofLight.name] then
				if data.youInInstance() and not data.youInRaid() and ally.infusion and ni.player.buff(54149) then
					if ally.hp < syncFL then
						if ni.unit.buff(ally.unit, skills.BeaconofLight.id, "player") then
							if ally.saviorhp > syncFL then
								return castSpell(ally.unit)
							else
								return castSpell(ally.savior)
							end
						else
							return castSpell(ally.unit)
						end
					end
				end
			end
			if isEnabled[skills.FlashofLight.name] and not isEnabled[skills.InfusionofLight.name] then
				if data.youInInstance() and not data.youInRaid() then
					if ally.hp <= syncFL and ally.ademahp > syncFL then
						if ni.unit.buff(ally.unit, skills.BeaconofLight.id, "player") then
							if ally.saviorhp > syncFL then
								return castSpell(ally.unit)
							else
								return castSpell(ally.savior)
							end
						else
							return castSpell(ally.unit)
						end
					end
				end
			end
		end,
		----------------------------------- 牺牲之手 -----------------------------------
		["牺牲之手"] = function()
			if
				isEnabled[skills.HandofSacrifice.name]
				and usable(skills.HandofSacrifice.id)
				and data.youInInstance()
				and not data.youInRaid()
			then
				local tank, offtank = ally.mainTank, ally.offTank
				for i = 1, #ni.members do
					if
						(
							ni.members[i].unit == tank.unit
							or ni.members[i].unit == offtank.unit
							or ni.members[i].unit == "focus"
						)
						and ni.members[i]:hp() < getValueToCast[skills.HandofSacrifice.name]
						and ni.unit.incombat(ni.members[i].unit)
						and #ni.unit.unitstargeting(ni.members[i].unit) >= 1
						and ni.members[i]:threat() >= 2
						and not data.paladin.HandActive(ni.members[i].unit)
						and valid(skills.HandofSacrifice.id, ni.members[i].unit, false, false, true)
					then
						ni.spell.cast(skills.HandofSacrifice.id, ni.members[i].unit)
						return true
					end
				end

				if #ni.members > 1 and not ni.player.buff(skills.DivineShield.id) then
					local membersBelow =
						ni.members.inrangebelow("player", 40, getValueToCast[skills.HandofSacrifice.name])
					if #membersBelow > 0 then
						local units = ni.unit.unitstargeting(membersBelow[1].unit)
						if
							#units >= 1
							and ni.player.hp() > 80
							and not data.paladin.HandActive(membersBelow[1].unit)
							and not membersBelow[1]:istank()
							and valid(skills.HandofSacrifice.id, membersBelow[1].unit, false, false, true)
							and not ni.unit.buff(membersBelow[1].unit, 64205)
						then
							ni.spell.cast(skills.HandofSacrifice.id, membersBelow[1].unit)
							return true
						end
					end
				elseif #ni.members > 1 and ni.player.buff(skills.DivineShield.id) then
					local membersBelow =
						ni.members.inrangebelow("player", 40, getValueToCast[skills.HandofSacrifice.name])
					local target = tank.unit or offtank.unit or nil
					if
						#membersBelow == 1
						and not data.paladin.HandActive(membersBelow[1].unit)
						and #ni.unit.unitstargeting(membersBelow[1].unit) >= 1
						and valid(skills.HandofSacrifice.id, membersBelow[1].unit, false, false, true)
						and not ni.unit.buff(membersBelow[1].unit, 64205)
					then
						ni.spell.cast(skills.HandofSacrifice.id, membersBelow[1].unit)
						return true
					end
					if
						target ~= nil
						and not data.paladin.HandActive(target)
						and #ni.unit.unitstargeting(target) >= 1
						and valid(skills.HandofSacrifice.id, target, false, false, true)
						and not ni.unit.buff(target, 64205)
					then
						ni.spell.cast(skills.HandofSacrifice.id, target)
						return true
					end
				end
			end
		end,
		----------------------------------- 拯救之手 -----------------------------------
		["拯救之手-队友"] = function()
			local tank, offtank = ally.mainTank, ally.offTank
			if #ni.members > 1 and isEnabled[skills.HandofSalvation.name] and usable(1038) then
				for i = 1, #ni.members do
					if ni.members[i].unit ~= tank.unit and ni.members[i].unit ~= offtank.unit then
						local units = ni.unit.unitstargeting(ni.members[i].unit)
						if
							ni.members[i]:threat() >= 2
							and #units >= 1
							and not ni.members[i]:istank()
							and ni.members[i].unit ~= "focus"
							and not data.paladin.HandActive(ni.members[i].unit)
							and valid(1038, ni.members[i].unit, false, true, true)
						then
							ni.spell.cast(1038, ni.members[i].unit)
							return true
						end
					end
				end
			end
		end,
		----------------------------------- 自由之手 -----------------------------------
		["自由之手"] = function()
			if isEnabled[skills.HandofFreedom.name] and usable(1044) then
				for i = 1, #ni.members do
					local mem = ni.members[i].unit
					local units = ni.unit.unitstargeting(ni.members[i].unit)
					if
						not ni.unit.ismoving(mem)
						and #units >= 1
						and ni.members[i]:threat() >= 2
						and data.paladin.FreedomUse(mem)
						and not data.paladin.HandActive(mem)
						and valid(1044, mem, false, false, true)
					then
						ni.spell.cast(1044, mem)
						return true
					end
				end
			end
		end,
		----------------------------------- 保护之手 -----------------------------------
		["保护之手"] = function()
			if isEnabled[skills.HandofProtection.name] and data.youInInstance() and not data.youInRaid() then
				if ni.unit.incombat("player") and #ni.members > 1 and usable(skills.HandofProtection.id) then
					for i = 1, #ni.members do
						if
							ni.members[i]:hp() < getValueToCast[skills.HandofProtection.name]
							and not ni.members[i]:istank()
							and ni.members[i].unit ~= "focus"
							and not data.paladin.HandActive(ni.members[i].unit)
							and valid(skills.HandofProtection.id, ni.members[i].unit, false, true, true)
						then
							ni.spell.cast(skills.HandofProtection.id, ni.members[i].unit)
							return true
						end
					end
				end
			end
		end,
		----------------------------------- 圣光审判 -----------------------------------
		["审判"] = function()
			if ally.hp < GetSetting("OutCombatHeal") then
				return
			end
			if
				not ni.unit.debuff("target", skills.JudgementofLight.name, "player")
				or ni.unit.debuffremaining("target", skills.JudgementofLight.name, "player") < 3
				or ni.player.buffremaining(54153) < 5 and ally.hp > GetSetting("OutCombatHeal")
			then
				if data.ValidUsable(20271, "target") and data.FacingLosCast(GetSpellInfo(20271), "target") then
					return true
				end
			end
		end,
		----------------------------------- 神圣愤怒 -----------------------------------
		["输出"] = function()
			local type = ni.unit.creaturetype("target")
			--神圣愤怒
			if not ni.spell.available(skills.HolyWrath.id) then
				return
			end
			local enemies = ni.player.enemiesinrange(10)
			local count = 0
			for i = 1, #enemies do
				local ct = ni.unit.creaturetype(enemies[i].guid)
				if
					(ct == 3 or ct == 6)
					and (ni.unit.iscasting(enemies[i].guid) or ni.unit.ischanneling(enemies[i].guid))
				then
					count = count + 1
				end
			end
			if count >= 1 then
				ni.spell.cast(skills.HolyWrath.name)
				return true
			end
			--奉献
			if
				ni.player.power() > 90
				and not data.youInRaid()
				and #ni.player.enemiesinrange(8) > 2
				and ni.unit.inmelee("player", "target")
				and usable(skills.Consecration.id)
			then
				ni.spell.cast(skills.Consecration.name)
				return true
			end
			--愤怒之锤
			if
				usable(skills.HammerofWrath.id)
				and not data.youInRaid()
				and ni.unit.hp("target") < 20
				and ni.player.power() > 90
				and valid(skills.HammerofWrath.id, "target", true, true)
			then
				ni.spell.cast(skills.HammerofWrath.name, "target")
				return true
			end
			--驱邪术
			if type == 3 or type == 6 then
				if
					ni.player.power() > 90
					and not data.youInRaid()
					and not ni.player.ismoving()
					and ni.spell.available(skills.Exorcism.id)
					and ni.spell.valid("target", skills.Exorcism.id, true, true)
				then
					ni.spell.cast(skills.Exorcism.name, "target")
					return true
				end
			end
			--正义盾击
			if
				not data.youInInstance()
				and not data.youInRaid()
				and data.ValidUsable(skills.ShieldofRighteousness.name, "target")
				and data.FacingLosCast(skills.ShieldofRighteousness.name, "target")
			then
				return true
			end
		end,
		----------------------------------- 清洁术 -----------------------------------
		["清洁术-驱散"] = function()
			if not ni.spell.gcd() then
				return TryDispel()
			end
		end,
		-----------------------------------
		["驱毒术-艾卓-尼鲁布"] = function()
			if ni.unit.id("boss1") ~= 28921 then
				return
			end
			if not ni.spell.gcd() then
				return TryDispel()
			end
		end,
		----------------------------------- 制裁之锤 -----------------------------------
		["制裁之锤"] = function()
			if isEnabled[skills.HammerofJustice.name] and usable(skills.HammerofJustice.id) then
				for i = 1, #ni.members do
					local ally = ni.members[i].unit
					if
						data.ControlMember(ally)
						and not data.UnderControlMember(ally)
						and ni.spell.valid(ally, skills.HammerofJustice.name, false, true, true)
					then
						ni.spell.cast(skills.HammerofJustice.id, ally)
						return true
					end
				end
				local enemies = ni.player.enemiesinrange(10)
				for i = 1, #enemies do
					local InterruptTargets = enemies[i].guid
					if
						getValueToCast[skills.HammerofJustice.name] == 0
						and ni.spell.shouldinterrupt(InterruptTargets)
						and not ni.unit.isboss(InterruptTargets)
						and ni.spell.valid(InterruptTargets, skills.HammerofJustice.id, true, true)
					then
						ni.spell.cast(skills.HammerofJustice.id, InterruptTargets)
						return true
					elseif
						getValueToCast[skills.HammerofJustice.name] > 0
						and ni.spell.shouldinterrupt(InterruptTargets, getValueToCast[skills.HammerofJustice.name])
						and not ni.unit.isboss(InterruptTargets)
						and ni.spell.valid(InterruptTargets, skills.HammerofJustice.id, true, true)
					then
						ni.spell.cast(skills.HammerofJustice.id, InterruptTargets)
						return true
					end
				end
			end
		end,
	}
	ni.bootstrap.profile("HE-神圣·圣骑士", queue, abilities, OnLoad, OnUnload)
else
	local queue = {
		"错误",
	}
	local abilities = {
		["错误"] = function()
			ni.vars.profiles.enabled = false
			if build > 30300 then
				ni.frames.floatingtext:message("抱歉! 仅支持 Wotlk 3.3.5:12340!")
			elseif data == nil then
				ni.frames.floatingtext:message("抱歉, 数据文件错误或缺失!")
			elseif skills == nil then
				ni.frames.floatingtext:message("抱歉, 技能文件错误或缺失!")
			end
		end,
	}
	ni.bootstrap.profile("HE-神圣·圣骑士", queue, abilities)
end

--[[ 有关宏

#showtooltip 光环掌握
/console Sound_EnableSFX 0
/stopcasting
/cast 光环掌握
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip 圣疗术
/console Sound_EnableSFX 0
/stopcasting
/cast [mod,@player][@mouseover,help,nodead][help][@targettarget,help][@player] 圣疗术
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip
/console Sound_EnableSFX 0
/cast [mod,@player][@mouseover,help,nodead][help][@targettarget,help][@player] 圣光术
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip 制裁之锤
/console Sound_EnableSFX 0
/stopcasting
/cast [@mouseover,harm,nodead][] 制裁之锤
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip 圣盾术
/console Sound_EnableSFX 0
/stopcasting
/cast 圣盾术
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip
/console Sound_EnableSFX 0
/stopcasting
/cast [mod,@player][@mouseover,help,nodead][help][@targettarget,help][@player] 保护之手
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1

--------------------------------
#showtooltip 神圣牺牲
/console Sound_EnableSFX 0
/stopcasting
/run local n="神圣牺牲";if UnitBuff("player",n)then CancelUnitBuff("player",n)end
/cast 神圣牺牲
/script UIErrorsFrame:Clear()
/console Sound_EnableSFX 1
/script if UnitBuff("player","神圣牺牲") and not UnitBuff("player","圣盾术") then CancelUnitBuff("player","神圣牺牲");end;
/cast 神圣牺牲
]]
