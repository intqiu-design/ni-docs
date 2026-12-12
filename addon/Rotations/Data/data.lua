-- 屏蔽机械工程
local machine = { 32666, 32667, 31144, 31146, 642, 7023, 19464, 27641, 2520, 480, 114, 36, 7897, 6233, 7849, 6230, 6225, 6232, 6234, 8035, 7800, 12327, 6235 }
-- 治疗职业驱散黑名单技能表 --
local dontdispel = {
	60814, 69674, 68786, 34916, 34917, 34919, 48159, 48160, 30404, 30405, 31117, 34438, 35183, 43522, 47841, 47843, 65812, 68154, 68155, 68156, 44461, 55359, 55360, 55361, 55362, 61429, 30108, 34914, 74562, 74792, 70867, 70338, 70405, 12890 }
for k, v in pairs(dontdispel) do
	ni.healing.debufftoblacklist(v)
end

-- 所有角色共享 --
local cbuff = { 71463, 66515, 52509, 30940, 60158, 59301, 642, 31224, 23920, 33786, 19263, 21892, 40733, 45438, 69051, 69056, 20223 }
local mbuff = { 66515, 52509, 30940, 59301, 45438, 33786, 21892, 40733, 69051 }
local tbuff = { 66515, 52509, 30940, 59301, 45438, 33786, 21892, 40733, 19263, 1022, 69051, 62519 }
local targetdebuff = { 49012, 33786, 18647, 10955, 10326, 14327 }
local forsdebuff = { 6215, 8122, 5484, 2637, 5246, 6358, 605, 22686, 74384, 49106, 35280, 36866, 7964 }
local pbuff = { 430, 433, 1129, 1135, 25990, 58984, 11392, 32612, 47585, 43182, 50024, 56678 } --55593死灵光环
local pdebuff = { 52509, 12540, 34661, 35334, 71289, 33684, 51750, 35856, 70157, 33173, 33652, 69645 }
local _, class = UnitClass("player")
local control = { 71289, 605 }
local undercontrol = { 33786, 64044, 10890, 12826, 28271, 61025, 61305, 61721, 61780, 20066, 10308, 14311, 47860, 6215, 17928, 51514 }
-- DK反魔法 --
local ams = {}
-- 德鲁伊资料 --
local flyform = { 783, 33357, 1066, 33943, 40120 }
-- 猎人资料 --
local creaturetypes = {
	[1] = 1494,
	[2] = 19879,
	[3] = 19878,
	[4] = 19880,
	[5] = 19882,
	[6] = 19884,
	[7] = 19883
}
--无法移动的技能
--专业技能-
local Professions = {
	Skinning = { 8613, 8617, 8618, 10768, 32678, 50305 },
	Engineering = { 4036, 4037, 4038, 12656, 30350, 51306 }
}
-- 猎人宠物主人的召唤debuff
local mcdebuffs = { 16469, 55080, 57050, 16566, 12252, 339, 43585, 40082, 43362, 64695, 5567, 50690, 72090, 52761, 64668,
	11820, 29951, 12484, 18099, 18977, 6984, 8056, 120, 34214, 29292, 3132, 89, 13018, 12323, 1715, 116, 29957, 12531, 6907, 9462,
	32651, 31589, 14897, 246, 25809, 5116, 37359, 15474, 745, 31368, 35247, 17333, 53322, 49704, 10852, 64803, 45334, 8312, 6533,
	47698, 13099, 12494, 35963, 23694, 3542, 4168, 4169, 31367, 49453, 40333, 19975, 22994, 48179, 49092, 50245, 56632, 39584,
	10017, 5403, 22519, 41086, 113, 13608, 62283, 4962, 37480, 19306, 54706, 58373, 51440, 32859, 56425, 8142, 25999, 122, 15471,
	50635, 61385, 52713, 62438 }
-- 火法/冰霜保护 --
local firedots = { 49233, 49512, 42891, 55360, 22959, 22284, 3261, 19641, 13899, 19717, 16071, 29922, 18543, 11829, 6725,
	13729, 19393, 8000, 16805, 17293, 22442, 5159, 5213, 13880, 23860, 6257, 9275, 17273, 9552 }
local frostdots = { 49236, 12494, 20680, 18763, 11836, 31249, 28547 }
-- 法术窃取 --
local stealable = { 30940, 59301, 57761, 57531, 12043, 44401, 54428, 51484, 43242, 31884, 2825, 32182, 1719, 17, 33763, 6940, 67106,
	67107, 67108, 66228, 67009, 48068, 122, 642, 20223 }
-- 圣骑士自由之手 --
local freedomdebuff = { 1908, 60814, 42842, 45524, 1715, 3408, 59638, 20164, 25809, 31589, 51585, 50040, 50041, 31124, 122,
	44614, 1604, 339, 45334, 58179, 61391, 19306, 19185, 35101, 5116, 2974, 61394, 54644, 50245, 50271, 54706, 4167, 33395, 55080,
	11113, 6136, 120, 116, 44614, 31589, 20170, 31125, 3409, 26679, 64695, 63685, 8056, 8034, 18118, 18223, 63311, 23694, 1715, 12323,
	39965, 55536, 13099, 29703, 32859, 32065 }
-- 萨满净化黑名单 --
local dontpurgebuff = {}
-- 术士暗影守卫--
local shadowdots = { 48125, 48160, 48300, 47864, 47813, 47857, 47855 }
-- 战士狂暴 --
local bersrage = { 6215, 8122, 5484, 2637, 5246, 6358 }
-- 检查治疗 data.ishealer(t)
local checkheal = { 33891, 20216, 31842, 31834, 55166, 53390, 59891, 63725, 63734, 33151, 64911, 70806, 70757 }
-- 德鲁伊/战士 共享 --
local bleedUp = { 33878, 33876, 46856 }
local enemiescount = 0
local data = {}
data.looted = {}
data.LastLoot = 0
data.Lastski = 0
data.LastSkilled = {}
data.LastDispel = 0
data.LastInterrupt = 0

data.containsMachine = function(id)
	for _, v in ipairs(machine) do
		if v == id then
			return true
		end
	end
	return false
end
-- 检查开始战斗 --
data.CDsaver = function(t)
	if ni.vars.combat.time ~= 0 and GetTime() - ni.vars.combat.time > 7 and ni.unit.hp(t) >= 5 then
		return true
	end
	return false
end

-- 检查开始战斗与 预估死亡时间TTD --
data.CDsaverTTD = function(t)
	if ni.vars.combat.time ~= 0 and GetTime() - ni.vars.combat.time > 5 and ni.unit.ttd(t) > 35 and ni.unit.hp(t) >= 5 then
		return true
	end
	return false
end

data.ControlMember = function(t)
	for _, v in ipairs(control) do
		if ni.unit.debuff(t, v) then
			return true
		end
	end
	return false
end

data.UnderControlMember = function(t)
	for _, v in ipairs(undercontrol) do
		if ni.unit.debuff(t, v) then
			return true
		end
	end
	return false
end
data.spellsucceeded = "none"
data.IsSpellCasted = function(s)
	local frame = CreateFrame("Frame")
	frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	frame:SetScript(
		"OnEvent",
		function(self, event, unit, spellName, _, _, spellID)
			if spellName == s and unit == "player" and data.spellsucceeded == "none" then
				data.spellsucceeded = "succeeded"
				return
			end
			return data.spellsucceeded == "none"
		end
	)
	return data.spellsucceeded
end

-- 检测治疗 data.ishealer(t)
data.ishealer = function(t)
	for _, v in ipairs(checkheal) do
		if ni.unit.buff(t, v) then
			return true
		end
	end
	return false
end
-- 通用暂停 check buffs --
data.PlayerBuffs = function(t)
	for _, v in ipairs(pbuff) do
		if ni.unit.buff(t, GetSpellInfo(v)) then
			return true
		end
	end
	return false
end
-- 通用暂停 --
data.UniPause = function()
	if
		IsMounted() or
		UnitInVehicle("player") or
		UnitIsDeadOrGhost("target") or
		UnitIsDeadOrGhost("player") or
		ni.unit.iscasting("player") or
		ni.unit.ischanneling("player") or
		ni.vars.combat.casting == true or
		data.PlayerBuffs("player") or
		not UnitAffectingCombat("player") or
		ni.player.islooting() or
		ni.player.issilenced() or
		ni.player.ispossessed() or
		ni.player.isstunned()
	then
		return true
	end
end
-- 战斗暂停变量 --
data.targetDebuffs = function(t)
	for _, v in ipairs(targetdebuff) do
		if ni.unit.debuff(t, GetSpellInfo(v)) then
			return true
		end
	end
	return false
end
data.casterStop = function(t)
	for _, v in ipairs(cbuff) do
		if (ni.unit.buff(t, GetSpellInfo(v)) or data.targetDebuffs(t)) then
			return true
		end
	end
	return false
end
data.meleeStop = function(t)
	for _, v in ipairs(mbuff) do
		if (ni.unit.buff(t, GetSpellInfo(v)) or data.targetDebuffs(t)) then
			return true
		end
	end
	return false
end
data.tankStop = function(t)
	for _, v in ipairs(tbuff) do
		if (ni.unit.buff(t, GetSpellInfo(v)) or data.targetDebuffs(t)) then
			return true
		end
	end
	return false
end
data.PlayerDebuffs = function()
	for _, v in ipairs(pdebuff) do
		if
			(ni.unit.debuff("player", GetSpellInfo(v)) or ni.player.debuffstacks(69766) >= 7 or
				(ni.unit.debuff("player", 305131, "EXACT") and ni.unit.debuffremaining("player", 305131, "EXACT") <= 3))
		then
			return true
		end
	end
	return false
end
--萨满不要净化检测
data.dontPurge = function(t)
	for _, v in ipairs(dontpurgebuff) do
		if ni.unit.buff(t, GetSpellInfo(v)) then
			return true
		end
	end
	return false
end

--被遗忘者的意志--
data.forsaken = function(t)
	for _, v in ipairs(forsdebuff) do
		if ni.unit.debuff(t, GetSpellInfo(v)) then
			return true
		end
	end
	return false
end

-- 检查地下城/团队 --
data.youInInstance = function()
	if IsInInstance() and select(2, GetInstanceInfo()) == "party" then
		return true
	end
	return false
end
data.youInRaid = function()
	if IsInInstance() and select(2, GetInstanceInfo()) == "raid" then
		return true
	end
	return false
end

-- 宠物跟随/攻击功能 --
data.petFollow = function()
	local pet = ni.objects["pet"]
	if not pet:exists() then
		return
	end
	local oldPetDistance = petDistance
	petDistance = pet:distance("player")
	local distanceThreshold = 1
	if not oldPetDistance or petDistance - oldPetDistance > distanceThreshold then
		ni.player.runtext("/petfollow")
	end
end

data.petAttack = function()
	local pet = ni.objects["pet"]
	if not pet:exists() then
		return
	end
	if not pet:combat() then
		ni.player.runtext("/petattack")
		petDistance = nil
	end
	if pet:combat() then
		ni.player.runtext("/petattack")
		petDistance = nil
	end
end
-- 检查装备 --
data.checkforSet = function(t, pieces)
	local count = 0
	for _, v in ipairs(t) do
		if IsEquippedItem(v) then
			count = count + 1
		end
	end
	if count >= pieces then
		return true
	else
		return false
	end
end
data.isHerbalism = function()
	if IsSpellKnown(2383) then
		return true
	else
		return false
	end
end
data.isMining = function()
	if IsSpellKnown(2580) then
		return true
	else
		return false
	end
end
data.isSkinning = function()
	for _, v in ipairs(Professions.Skinning) do
		if IsSpellKnown(v) then
			return true
		end
	end
end
data.isEngineering = function()
	for _, v in ipairs(Professions.Engineering) do
		if IsSpellKnown(v) then
			return true
		end
	end
end

local classlower = string.lower(class)
if classlower == "deathknight" then
	classlower = "dk"
end
data[classlower] = {}
if classlower == "dk" then
	data[classlower].LastIcy = 0
	data[classlower].icy = function()
		return ni.unit.debuffremaining("target", 55095, "player")
	end
	data[classlower].plague = function()
		return ni.unit.debuffremaining("target", 55078, "player")
	end
	-- 天狼星定制 T5 --
	data[classlower].itemsetT5DPS = { 81241, 80867, 80861, 80927, 82812, 103491, 103492, 103493, 103494, 103495 }
	data[classlower].itemsetT4tank = { 63462, 55792, 56291, 56323, 56435, 100494, 100488, 100491, 100492, 100493 }
	data[classlower].itemsetT4DPS = { 55848, 55207, 55254, 55784, 56104, 100489, 100485, 100486, 100487, 100490 }
elseif classlower == "druid" then
	data[classlower].lastTouch = 0
	data[classlower].LastShout = 0
	data[classlower].LastRegrowth = 0
	data[classlower].LastNourish = 0
	data[classlower].mFaerieFire = function()
		return ni.unit.debuff("target", 770)
	end
	data[classlower].fFaerieFire = function()
		return ni.unit.debuff("target", 16857)
	end
	data[classlower].iSwarm = function()
		return select(7, ni.unit.debuff("target", 48468, "player"))
	end
	data[classlower].mFire = function()
		return select(7, ni.unit.debuff("target", 48463, "player"))
	end
	data[classlower].lunar = function()
		return select(7, ni.unit.buff("player", 48517))
	end
	data[classlower].solar = function()
		return select(7, ni.unit.buff("player", 48518))
	end
	data[classlower].berserk = function()
		return ni.unit.buff("player", 50334)
	end
	data[classlower].lacerate = function()
		return ni.unit.debuffremaining("target", GetSpellInfo(48568), "player")
	end
	data[classlower].rip = function()
		return ni.unit.debuffremaining("target", GetSpellInfo(49800), "player")
	end
	data[classlower].rake = function()
		return ni.unit.debuffremaining("target", GetSpellInfo(48574), "player")
	end
	data[classlower].tiger = function()
		return ni.unit.buff("player", 50213)
	end
	data[classlower].savage = function()
		return ni.unit.buffremaining("player", GetSpellInfo(52610))
	end
	-- 流血增益 --
	data[classlower].BleedBuff = function(t)
		for _, v in ipairs(bleedUp) do
			if ni.unit.debuff(t, GetSpellInfo(v)) then
				return true
			end
		end
		return false
	end
	data[classlower].DruidStuff = function(t)
		for _, v in ipairs(flyform) do
			if ni.unit.buff(t, v) then
				return true
			end
		end
		return false
	end
	local markbuff = { 1126, 21849 }
	data[classlower].markbuffs = function(t)
		for _, v in ipairs(markbuff) do
			if ni.unit.buff(t, GetSpellInfo(v)) then
				return true
			end
		end
		return false
	end
elseif classlower == "hunter" then
	data[classlower].LastMD = 0
	data[classlower].LastScat = 0
	data[classlower].LastTrack = 0
	data[classlower].LastScare = 0
	data[classlower].LastMisdr = 0
	data[classlower].LastDis = 0
	data[classlower].Tracked = false
	data[classlower].lastKC = 0
	data[classlower].MastersCall = function(t)
		if #ni.members > 1 then
			for _, v in ipairs(mcdebuffs) do
				if ni.unit.debuff(t, GetSpellInfo(v)) then
					return true
				end
				return false
			end
		end
	end
	data[classlower].serpstring = function()
		return ni.unit.debuffremaining("target", 49001, "player")
	end
	data[classlower].viperstring = function()
		return ni.unit.debuffremaining("target", 3034, "player")
	end
	data[classlower].scorpstring = function()
		return ni.unit.debuffremaining("target", 3043, "player")
	end
	data[classlower].exploshot = function()
		return ni.unit.debuff("target", 60053, "player")
	end
	data[classlower].setTracking = function()
		local creaturetype = ni.unit.creaturetype("target")
		local spellid = creaturetypes[creaturetype]
		if
			spellid ~= nil and UnitAffectingCombat("player") and ni.unit.exists("target") and ni.spell.isinstant(spellid) and
			ni.spell.available(spellid) and
			GetTime() - data.hunter.LastTrack > 3
		then
			data.hunter.LastTrack = GetTime()
			ni.spell.cast(spellid)
		end
	end
elseif classlower == "mage" then
	data[classlower].isaebuff = function()
		local aebuff = { 43002, 61316, 57567, 42995, 61024 }
		for i = 1, #aebuff do
			if ni.player.buff(GetSpellInfo(aebuff[i])) then
				return true
			end
		end
	end
	data[classlower].isarmores = function()
		local armoresbuff = { 30482, 7302, 6117, 168 }
		for i = 1, #armoresbuff do
			if ni.player.buff(GetSpellInfo(armoresbuff[i])) then
				return true
			end
		end
	end
	data[classlower].Flamestrike = 0
	data[classlower].LastScorch = 0
	data[classlower].LBomb = function()
		return ni.unit.debuff("target", 55360, "player")
	end
	data[classlower].fnova = function()
		return ni.unit.debuff("target", 42917, "player")
	end
	data[classlower].fbite = function()
		return ni.unit.debuff("target", 12494, "player")
	end
	data[classlower].freeze = function()
		return ni.unit.debuff("target", 33395, "player")
	end
	data[classlower].FoF = function()
		return ni.player.buff(44545)
	end
	-- T4定制  --
	data[classlower].itemsetT4 = { 29076, 29077, 29078, 29079, 29080, 100460, 100461, 100462, 100463, 100464 }
	-- 法师守卫 --
	data[classlower].FireWard = function()
		for _, v in ipairs(firedots) do
			if ni.player.debuff(GetSpellInfo(v)) then
				return true
			end
		end
		return false
	end
	data[classlower].FrostWard = function()
		for _, v in ipairs(frostdots) do
			if ni.player.debuff(GetSpellInfo(v)) then
				return true
			end
		end
		return false
	end
	data[classlower].isStealable = function(t)
		for i, v in ipairs(stealable) do
			local _, _, _, _, _, _, _, _, StealableSpell = ni.unit.buff(t, v)
			if StealableSpell then
				return true
			end
		end
		return false
	end
elseif classlower == "paladin" then
	data[classlower].LastSeal = 0
	data[classlower].LastTrack = 0
	data[classlower].LastTurn = 0
	data[classlower].LastHoly = 0
	data[classlower].forb = function()
		return ni.player.debuff(25771)
	end
	data[classlower].seals = function()
		return ni.player.buff(31801) or ni.player.buff(53736) or ni.player.buff(20375) or ni.player.buff(20165) or
			ni.player.buff(20166) or
			ni.player.buff(21084) or
			ni.player.buff(20164) or
			false
	end
	data[classlower].aow = function()
		return ni.player.buff(59578)
	end
	data[classlower].itemsetT10 = { 51270, 51271, 51272, 51273, 51274, 51165, 51166, 51167, 51168, 51169, 50865, 50866, 50867, 50868, 50869 }
	-- Custom T5（治愈者）--
	data[classlower].itemsetT5Heal = { 30134, 30135, 30136, 30137, 30138, 103426, 103427, 103428, 103429, 103430 }
	data[classlower].HandActive = function(t)
		if ni.unit.buff(t, 1044) or ni.unit.buff(t, 1022) or ni.unit.buff(t, 6940) or ni.unit.buff(t, 1038) then
			return true
		end
		return false
	end
	data[classlower].FreedomUse = function(t)
		for _, v in ipairs(freedomdebuff) do
			if ni.unit.debuff(t, v) then
				return true
			end
		end
		return false
	end
elseif classlower == "priest" then
	data[classlower].LastVamp = 0
	data[classlower].LastSWP = 0
	data[classlower].LastPlague = 0
	data[classlower].LastShackle = 0
	data[classlower].LastGreater = 0
	data[classlower].LastHymnCastTime = 0
	data[classlower].vamp = function()
		return ni.unit.debuff("target", GetSpellInfo(34914), "player")
	end
	data[classlower].SWP = function()
		return ni.unit.debuff("target", GetSpellInfo(589), "player")
	end
	data[classlower].dplague = function()
		return ni.unit.debuff("target", GetSpellInfo(2944), "player")
	end
	-- 天狼星定制 T4 --
	data[classlower].itemsetT4DPS = { 29056, 29057, 29058, 29059, 29060, 100440, 100441, 100442, 100443, 100444 }
	-- 血色侍僧的法衣 --
	data[classlower].itemsetT10 = { 51259, 51258, 51257, 51256, 51255, 51180, 51181, 51182, 51183, 51184, 50391, 50392, 50393, 50394, 50396 }
elseif classlower == "rogue" then
	data[classlower].lastCS = 0
	data[classlower].Ambush = "过渡"
	data[classlower].lastHem = 0
	data[classlower].pp = {}
	data[classlower].SnD = function()
		return ni.unit.buffremaining("player", 6774)
	end
	data[classlower].Hunger = function()
		return ni.unit.buffremaining("player", 63848)
	end
	data[classlower].envenom = function()
		return ni.unit.buff("player", 57993)
	end
	data[classlower].Rup = function()
		return ni.unit.debuffremaining("target", 48672, "player")
	end
	data[classlower].OGar = function()
		return ni.unit.debuff("target", 48676)
	end
elseif classlower == "shaman" then
	data[classlower].LastPurge = 0
	data[classlower].LastWave = 0
	data[classlower].OutofCombat = 0
	data[classlower].LastTotemCast = 0
	-- 萨满增强T10 --
	data[classlower].itemsetT10Enc = { 50830, 50831, 50832, 50833, 50834, 51195, 51196, 51197, 51198, 51199, 51240, 51241, 51242, 51243, 51244 }
	data[classlower].canPurge = function(t)
		for i = 1, 40 do
			local _, _, _, _, Type = UnitBuff(t, i)
			if Type == "Magic" and not data.dontPurge(t) then
				return true
			end
		end
		return false
	end
	data[classlower].flameshock = function()
		return ni.unit.debuff("target", GetSpellInfo(8050), "player")
	end
elseif classlower == "warlock" then
	data[classlower].LastSummon = 0
	data[classlower].LastCorrupt = 0
	data[classlower].LastCurse = 0
	data[classlower].LastShadowbolt = 0
	data[classlower].Lastimmolate = 0
	data[classlower].LastUA = 0
	data[classlower].LastHaunt = 0
	data[classlower].HauntDelay = 0
	data[classlower].LastSeed = 0
	data[classlower].LastBanish = 0
	data[classlower].lastCreatime = 0
	data[classlower].lastEnchantime = 0
	data[classlower].bindSoul = 0
	data[classlower].lastTap = 0
	data[classlower].dotspell = 0

	--语言诅咒
	data[classlower].cot = function()
		return ni.unit.debuff("target", GetSpellInfo(1714), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(1714),
			"player"
		)
	end
	--元素诅咒
	data[classlower].elem = function()
		return ni.unit.debuff("target", GetSpellInfo(47865), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47865),
			"player"
		)
	end
	--厄运诅咒
	data[classlower].doom = function()
		return ni.unit.debuff("target", GetSpellInfo(47867), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47867),
			"player"
		)
	end
	--痛苦诅咒
	data[classlower].agony = function()
		return ni.unit.debuff("target", GetSpellInfo(47864), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47864),
			"player"
		)
	end
	--腐蚀术
	data[classlower].corruption = function()
		return ni.unit.debuff("target", GetSpellInfo(47813), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47813),
			"player"
		)
	end
	--腐蚀之种
	data[classlower].seed = function()
		return ni.unit.debuff("target", GetSpellInfo(27243), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(27243),
			"player"
		)
	end
	--鬼影缠身
	data[classlower].haunt = function()
		return ni.unit.debuff("target", GetSpellInfo(59164), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(59164),
			"player"
		)
	end
	--痛苦无常
	data[classlower].ua = function()
		return ni.unit.debuff("target", GetSpellInfo(47843), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47843),
			"player"
		)
	end
	--献祭
	data[classlower].immolate = function()
		return ni.unit.debuff("target", GetSpellInfo(47811), "player"), ni.unit.debuffremaining(
			"target",
			GetSpellInfo(47811),
			"player"
		)
	end
	data[classlower].eplag = function()
		return ni.unit.debuff("target", GetSpellInfo(51735)), ni.unit.debuffremaining("target", GetSpellInfo(51735))
	end
	--德增益
	data[classlower].earmoon = function()
		return ni.unit.debuff("target", GetSpellInfo(60433)), ni.unit.debuffremaining("target", GetSpellInfo(60433))
	end
	-- 天狼星定制 T4 --
	data[classlower].itemsetT4 = { 28963, 28964, 28966, 28967, 28968, 100400, 100401, 100402, 100403, 100404 }
	data[classlower].itemsetT10 = { 50240, 50241, 50242, 50243, 50244, 51205, 51206, 51207, 51208, 51209, 51230, 51231, 51232, 51233, 51234 }
	-- 暗影结界 --
	data[classlower].ShadowWard = function()
		for _, v in ipairs(shadowdots) do
			if ni.player.debuff(v) then
				return true
			end
		end
		return false
	end
elseif classlower == "warrior" then
	data[classlower].LastShout = 0
	data[classlower].rend = function()
		return ni.unit.debuffremaining("target", GetSpellInfo(772), "player")
	end
	data[classlower].hams = function()
		return ni.unit.debuffremaining("target", GetSpellInfo(1715), "player")
	end
	data[classlower].Berserk = function()
		for _, v in ipairs(bersrage) do
			if ni.player.debuff(v) then
				return true
			end
		end
		return false
	end
end

--不能移动
local immovableBuffs = { 58984, 32612, 11392, 433, 430, 48400, 58823, 52696 }
local immovableDebuffs = { 16469, 745, 35247, 31409, 8312, 45334, 49704, 17333, 55080, 57050, 16566, 12252, 23694, 35963, 12494, 53442,
	49453, 339, 19975, 43585, 48179, 49092, 50245, 56632, 39584, 5567, 5403, 113, 41086, 55041, 51240, 122, 61385, 8142, 11820, 64668, 52761,
	72090, 50690, 64695, 43362, 32859, 51440, 54706, 58373, 19306, 52713, 37480, 4962, 62438, 40082 }
--无敌 增
local invulnerableBuffs = { 69051, 59301, 45438, 40733, 33786, 30940, 21892, 19263, 1022 }
--无敌 减
local invulnerableDebuffs = { 33786, 18647, 10955 }
--眩晕
local stunDebuffs = { 70157, 52509, 51750, 35856, 33173, 19134, 66547, 53365, 59365, 52524, 69645, 56935, 60236 }
--变形
local transformableBuffs = { 52509, 12826, 13323, 58537 }
--不可攻击
local doNotAttackDebuffs = { 69172 }
--不要驱散
local doNotDissipateBuffs = { 12890, 70336, 15530, 56775, 56837, 12737, 38384, 15244, 30633, 47698, 57050, 15063, 61462, 57825, 61461, 59251, 59258, 59253 }
------------------------------------------------------
data.ImmovableBuffActive = function(target)
	return ni.unit.buffs(target, table.concat(immovableBuffs, "||"), "EXACT")
end
------------------------------------------------------
data.unitIsTransformed = function(target)
	return ni.unit.buffs(target, table.concat(transformableBuffs, "||"), "EXACT")
end
------------------------------------------------------
data.InvulnerableDebuffActive = function(target)
	return ni.unit.debuffs(target, table.concat(invulnerableDebuffs, "||"), "EXACT")
end
------------------------------------------------------
data.InvulnerableBuffActive = function(target)
	return ni.unit.buffs(target, table.concat(invulnerableBuffs, "||"), "EXACT") or
		data.InvulnerableDebuffActive("target")
end
------------------------------------------------------
data.StunDebuffActive = function(target)
	return ni.unit.debuffs(target, table.concat(stunDebuffs, "||"), "EXACT")
end
------------------------------------------------------
data.cantAttackDebuffActive = function(target)
	return ni.unit.debuffs(target, table.concat(doNotAttackDebuffs, "||"), "EXACT")
end
------------------------------------------------------
data.doNotDissipateIt = function(target)
	return ni.unit.debuffs(target, table.concat(doNotDissipateBuffs, "||"), "EXACT")
end
------------------------------------------------------
local membersInRange = {}
local membersBelow = {}
local enemies = {}
data.hstones = { 36894, 36893, 36892, 36891, 36890, 36889, 22105, 22104, 22103, 19013, 19012, 9421, 5512, 5511, 5510, 5509, 19011, 19010, 19005, 19004 }
data.hpotions = { 43569, 33447, 39671, 22850, 22829, 13446, 3928, 1710, 929, 858, 118 }
data.mpotions = { 43570, 33448, 22850, 22832, 13444, 13443, 6149, 4791, 3827, 3385, 2455 }
data.SoulStones = { 36895, 16892, 16893, 16895, 16896, 22116, 5232 }
data.Spellstone = { 41196, 41195, 41194, 41193, 41192, 41191 }
data.Firestone = { 41174, 41173, 40773, 41172, 41171, 41169, 41170 }
data.ManaGem = { 5513, 5514 }

------------------------------------------------------
data.membersinrange = function(unit, distance)
	table.wipe(membersInRange)
	for _, member in ipairs(ni.members) do
		local unitDistance = ni.unit.distance(member.unit, unit)
		if unitDistance ~= nil and unitDistance <= distance then
			tinsert(membersInRange, member)
		end
	end
	table.sort(
		membersInRange,
		function(x, y)
			return x.hp < y.hp
		end
	)
	return membersInRange
end
------------------------------------------------------
data.membersinrangebelow = function(unit, distance, hp)
	table.wipe(membersBelow)
	for _, v in ipairs(ni.members.inrange(unit, distance)) do
		if v.hp < hp then
			tinsert(membersBelow, v)
		end
	end
	return membersBelow
end
------------------------------------------------------
data.filter = function(incommingTable, callback)
	local out = {}
	for k, v in pairs(incommingTable) do
		if callback(v, k, incommingTable) then
			table.insert(out, v)
		end
	end
	return out
end
------------------------------------------------------
data.LosCast = function(spellName, target)
	if ni.player.los(target) and IsSpellInRange(spellName, target) == 1 then
		ni.spell.cast(spellName, target)
		return true
	end
	return false
end
------------------------------------------------------
data.FacingLosCast = function(spell, tar)
	if ni.player.isfacing(tar, 145) and ni.player.los(tar) and IsSpellInRange(spell, tar) == 1 then
		ni.spell.cast(spell, tar)
		return true
	end
	return false
end
------------------------------------------------------
data.ValidUsable = function(id, tar)
	if ni.spell.available(id) and ni.spell.valid(tar, id, true, true) then
		return true
	end
	return false
end
------------------------------------------------------
data.ActiveEnemies = function(range)
	table.wipe(enemies)
	enemies = ni.unit.enemiesinrange("target", range)
	for k, v in ipairs(enemies) do
		if ni.player.threat(v.guid) == -1 then
			table.remove(enemies, k)
		end
	end
	return #enemies
end
------------------------------------------------------
data.EnemiesAround = function(range)
	table.wipe(enemies)
	enemies = ni.player.enemiesinrange(range)
	for k, v in ipairs(enemies) do
		if ni.player.threat(v.guid) == -1 then
			table.remove(enemies, k)
		end
	end
	return #enemies
end
data.nonThreatCount = function(range)
	counts = 0
	t = ni.player.enemiesinrange(range)
	pguid = UnitGUID("player")
	for i = 1, #t do
		tar = t[i].guid
		target = ni.objects[tar]
		if target:target() ~= pguid then
			counts = counts + 1
		end
	end
	return counts
end
------------------------------------------------------
data.StopNi = function()
	return IsMounted() or UnitIsDeadOrGhost("target") or UnitIsDeadOrGhost("player") or UnitChannelInfo("player") ~= nil or
		UnitCastingInfo("player") ~= nil or
		ni.vars.combat.casting == true or
		UnitInVehicle("player") or
		data.ImmovableBuffActive("player") or
		data.unitIsTransformed("player") or
		data.InvulnerableBuffActive("target") or
		data.StunDebuffActive("player") or
		data.cantAttackDebuffActive("player") or
		ni.unit.issilenced("player") or
		ni.unit.isstunned("player") or
		ni.player.buff(GetSpellInfo(46755)) or
		ni.player.buff(GetSpellInfo(1133)) or
		ni.player.buff(GetSpellInfo(435))
end
------------------------------------------------------
data.TotemTimeRemaining = function(slot, name)
	if not HasTotem(slot, name) then
		return 0
	end
	local _, _, startTime, duration = GetTotemInfo(slot)
	return startTime + duration - GetTime()
end
------------------------------------------------------
data.inputs = function(str)
	t = {}
	if str ~= nil or 0 then
		for v in string.gmatch(str, "%S+") do
			table.insert(t, v)
		end
		return t
	end
end
data.wowTimetoString = function(time)
	local seconds = mod(floor(time), 60)
	local minutes = mod(floor(time / 60), 60)
	local hours = mod(floor(time / 3600), 24)
	local days = floor(time / 86400)
	if time >= 0 and time < 60 then
		if seconds == 1 then
			return seconds .. " second"
		else
			return seconds .. " seconds"
		end
	elseif time >= 60 and time < 3600 then
		if minutes >= 2 and seconds >= 2 then
			return minutes .. "分" .. seconds .. "秒"
		elseif minutes == 1 and seconds >= 2 then
			return minutes .. "分" .. seconds .. "秒"
		elseif minutes >= 2 and seconds == 1 then
			return minutes .. "分" .. seconds .. "秒"
		elseif minutes == 1 and seconds == 1 then
			return minutes .. "分" .. seconds .. "秒"
		elseif minutes == 1 and seconds == 0 then
			return minutes .. "分"
		elseif minutes >= 2 and seconds == 0 then
			return minutes .. "分"
		end
	elseif time >= 3600 and time < 86400 then
		if hours >= 2 and minutes >= 2 then
			return hours .. "小时" .. minutes .. "分"
		elseif hours == 1 and minutes >= 2 then
			return hours .. "小时" .. minutes .. "分"
		elseif hours >= 2 and minutes == 1 then
			return hours .. "小时" .. minutes .. "分"
		elseif hours == 1 and minutes == 1 then
			return hours .. "小时" .. minutes .. "分"
		elseif hours == 1 and minutes == 0 then
			return hours .. "小时"
		elseif hours >= 2 and minutes == 0 then
			return hours .. "小时"
		end
	elseif time >= 86400 and time < 2592000 then
		if days >= 2 and hours >= 2 then
			return days .. "天" .. hours .. "小时"
		elseif days == 1 and hours >= 2 then
			return days .. "天" .. hours .. "小时"
		elseif days >= 2 and hours == 1 then
			return days .. "天" .. hours .. "小时"
		elseif days == 1 and hours == 1 then
			return days .. "天" .. hours .. "小时"
		elseif days == 1 and hours == 0 then
			return days .. "天"
		elseif days >= 2 and hours == 0 then
			return days .. "天"
		end
	elseif time >= 2592000 then
		return "\n..."
	end
end
return data
