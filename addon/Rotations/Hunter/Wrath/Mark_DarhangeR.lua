local data = ni.utils.require("data");
local popup_shown = false;
local enemies = { };
local build = select(4, GetBuildInfo());
local level = UnitLevel("player");
local function ActiveEnemies()
	table.wipe(enemies);
	enemies = ni.unit.enemiesinrange("target", 7);
	for k, v in ipairs(enemies) do
		if ni.player.threat(v.guid) == -1 then
			table.remove(enemies, k);
		end
	end
	return #enemies;
end
if build == 30300 and data then
local items = {
	settingsfile = "DarhangeR_Marksman.xml",
	{ type = "title", text = "射击猎人 by |c0000CED1DarhangeR" },
	{ type = "separator" },
	{ type = "title", text = "|cffFFFF00主要设置" },
	{ type = "separator" },
	{ type = "entry", text = "龙鹰守护（法力上限）", tooltip = "当玩家法力值 > % 时使用该技能", value = 85, key = "dragon" },
	{ type = "entry", text = "蝰蛇守护（法力阈值）", tooltip = "当玩家法力值 < % 时使用该技能", value = 15, key = "viper" },
	{ type = "entry", text = "治疗宠物", tooltip = "当宠物生命值 < % 时使用该技能", enabled = true, value = 80, key = "mendpet" },
	{ type = "entry", text = "自动打断", tooltip = "自动检测并打断所有可打断的施法", enabled = true, key = "autointerrupt" },
	{ type = "entry", text = "调试输出", tooltip = "遇到问题时开启此项以便调试", enabled = false, key = "Debug" },
	{ type = "separator" },
	{ type = "title", text = "|cff00C957防御设置" },
	{ type = "separator" },
	{ type = "entry", text = "假死", tooltip = "使用该技能清除仇恨", enabled = true, key = "feign" },
	{ type = "entry", text = "威慑", tooltip = "当玩家生命值 < % 时使用该技能", enabled = true, value = 25, key = "deterrence" },
	{ type = "entry", text = "治疗石", tooltip = "当玩家生命值 < % 时使用术士治疗石（如果有）", enabled = true, value = 35, key = "healthstoneuse" },
	{ type = "entry", text = "治疗药水", tooltip = "当玩家生命值 < % 时使用治疗药水（如果有）",  enabled = true, value = 30, key = "healpotionuse" },
	{ type = "entry", text = "法力药水", tooltip = "当玩家法力值 < % 时使用法力药水（如果有）", enabled = true, value = 25, key = "manapotionuse" },
	{ type = "separator" },
	{ type = "title", text = "|cffEE4000输出设置" },
	{ type = "separator" },
	{ type = "entry", text = "恐吓野兽（自动使用）", tooltip = "自动检测并对合适的敌人使用该技能", enabled = false, key = "scare" },
};
local function GetSetting(name)
    for k, v in ipairs(items) do
        if v.type == "entry"
         and v.key ~= nil
         and v.key == name then
            return v.value, v.enabled
        end
        if v.type == "dropdown"
         and v.key ~= nil
         and v.key == name then
            for k2, v2 in pairs(v.menu) do
                if v2.selected then
                    return v2.value
                end
            end
        end
        if v.type == "input"
         and v.key ~= nil
         and v.key == name then
            return v.value
        end
    end
end;
local function OnLoad()
	ni.GUI.AddFrame("Mark_DarhangeR", items);
end
local function OnUnLoad()  
	ni.GUI.DestroyFrame("Mark_DarhangeR");
end

local queue = {
	"窗口提示",
	"取消威慑",
	"通用暂停",
	"自动选目标",
	"强击光环",
	"龙鹰守护",
	"蝰蛇守护",
	"宠物：凤凰之心",
	"治疗宠物",
	"猎人印记",
	"自动跟踪目标",
	"战斗特定暂停",
	"宠物攻击/跟随",
	"治疗石（使用）",
	"治疗药水（使用）",
	"法力药水（使用）",
	"种族技能",
	"使用工程手套",
	"饰品",
	"沉默射击（打断）",
	"威慑",
	"摔绊",
	"乱射",
	"冰冻之箭",
	"急速射击",
	"宠物：狂野召唤",
	"准备就绪",
	"杀戮命令",
	"误导",
	"假死",
	"猫鼬撕咬",
	"猛禽一击",
	"宁神射击",
	"恐吓野兽（自动使用）",
	"致命射击",
	"多重射击（AoE）",
	"毒蛇钉刺",
	"奇美拉射击",
	"瞄准射击",
	"奥术射击",
	"稳固射击",
}
local abilities = {
-----------------------------------
	["通用暂停"] = function()
		if data.UniPause() then
			return true
		end
		ni.vars.debug = select(2, GetSetting("Debug"));
	end,
-----------------------------------
	["自动选目标"] = function()
		if UnitAffectingCombat("player")
		 and ((ni.unit.exists("target")
		 and UnitIsDeadOrGhost("target")
		 and not UnitCanAttack("player", "target")) 
		 or not ni.unit.exists("target")) then
			ni.player.runtext("/targetenemy")
		end
	end,
-----------------------------------
	["自动跟踪目标"] = function()
		if select(5, GetTalentInfo(3,1)) > 3 then
		 if not UnitAffectingCombat("player") 
		  and GetTime() - data.hunter.LastTrack > 3 then
				SetTracking(nil);	
		 end
		 if UnitAffectingCombat("player")
		  and ni.unit.exists("target") then	  
				data.hunter.setTracking();
			end	
		end
	end,
-----------------------------------
	["强击光环"] = function()
		if not ni.player.buff(19506)
		 and ni.spell.available(19506) then
			ni.spell.cast(19506)
			return true
		end
	end,
-----------------------------------
	["龙鹰守护"] = function()
		local value = GetSetting("dragon");
		if not ni.player.buff(61847)
		 and ni.spell.available(61847)
		 and ni.player.power() > value then
			ni.spell.cast(61847)
			return true
		end
	end,
-----------------------------------
	["蝰蛇守护"] = function()
		local value = GetSetting("viper");
		if not ni.player.buff(34074)
		 and ni.spell.available(34074)
		 and ni.player.power() < value then
			ni.spell.cast(34074)
			return true
		end
	end,
-----------------------------------
	["宠物攻击/跟随"] = function()
		if ni.unit.hp("playerpet") < 20
		 and ni.unit.exists("playerpet")
		 and ni.unit.exists("target")
		 and UnitIsUnit("target", "pettarget")
		 and ni.unit.buff("pet", 48990)
		 and not UnitIsDeadOrGhost("playerpet") then
			data.petFollow()
		 else
		if UnitAffectingCombat("player")
		 and ni.unit.exists("playerpet")
		 and ni.unit.hp("playerpet") > 60
		 and ni.unit.exists("target")
		 and not UnitIsUnit("target", "pettarget")
		 and not UnitIsDeadOrGhost("playerpet") then 
			data.petAttack()
			end
		end
	end,
-----------------------------------
	["治疗宠物"] = function()
		local value, enabled = GetSetting("mendpet");
		if enabled
		 and ni.unit.hp("playerpet") < value
		 and not ni.unit.buff("pet", 48990)
		 and ni.unit.exists("playerpet")
		 and UnitInRange("playerpet")
		 and ni.spell.available(48990)
		 and not UnitIsDeadOrGhost("playerpet") then
			ni.spell.cast(48990)
			return true
		end
	end,
-----------------------------------
	["猎人印记"] = function()
		if ( ni.vars.combat.cd or ni.unit.isboss("target") ) 
		 and not ni.unit.debuff("target", 53338)
		 and ni.spell.available(53338)		 
		 and ni.spell.valid("target", 53338, true, true) then
			ni.spell.cast(53338)
			return true
		end
	end,
-----------------------------------
	["取消威慑"] = function()
		local p="player" for i = 1,40 
		do local _,_,_,_,_,_,_,u,_,_,s=ni.player.buff(p,i)
		 if ni.player.hp() > 45
		 and u==p and s==19263 then
				CancelUnitBuff(p,i)
				break 
			end
		end
	end,
-----------------------------------
	["战斗特定暂停"] = function()
		if data.meleeStop("target")
		 or data.PlayerDebuffs("player")
		 or UnitCanAttack("player","target") == nil
		 or (UnitAffectingCombat("target") == nil 
		 and ni.unit.isdummy("target") == nil 
		 and UnitIsPlayer("target") == nil) then 
			return true
		end
	end,
-----------------------------------
	["治疗石（使用）"] = function()
		local value, enabled = GetSetting("healthstoneuse");
		local hstones = { 36892, 36893, 36894 }
		for i = 1, #hstones do
			if enabled
			 and ni.player.hp() < value
			 and ni.player.hasitem(hstones[i]) 
			 and ni.player.itemcd(hstones[i]) == 0 then
				ni.player.useitem(hstones[i])
				return true
			end
		end	
	end,
-----------------------------------
	["治疗药水（使用）"] = function()
		local value, enabled = GetSetting("healpotionuse");
		local hpot = { 33447, 43569, 40087, 41166, 40067 }
		for i = 1, #hpot do
			if enabled
			 and ni.player.hp() < value
			 and ni.player.hasitem(hpot[i])
			 and ni.player.itemcd(hpot[i]) == 0 then
				ni.player.useitem(hpot[i])
				return true
			end
		end
	end,
-----------------------------------
	["法力药水（使用）"] = function()
		local value, enabled = GetSetting("manapotionuse");
		local mpot = { 33448, 43570, 40087, 42545, 39671 }
		for i = 1, #mpot do
			if enabled
			 and ni.player.power() < value
			 and ni.player.hasitem(mpot[i])
			 and ni.player.itemcd(mpot[i]) == 0 then
				ni.player.useitem(mpot[i])
				return true
			end
		end
	end,
-----------------------------------
	["种族技能"] = function()
		local hracial = { 33697, 20572, 33702, 26297 }
		local alracial = { 20594, 28880 }
		--- Undead
		if data.forsaken("player")
		 and IsSpellKnown(7744)
		 and ni.spell.available(7744) then
				ni.spell.cast(7744)
				return true
		end
		--- Horde race
		for i = 1, #hracial do
		if ( ni.vars.combat.cd or ni.unit.isboss("target") )
		 and IsSpellKnown(hracial[i])
		 and ni.spell.available(hracial[i])
		 and data.CDsaverTTD("target")
		 and ni.spell.valid("target", 49052) then 
					ni.spell.cast(hracial[i])
					return true
			end
		end
		--- Ally race
		for i = 1, #alracial do
		if ni.spell.valid("target", 49052)
		 and ni.player.hp() < 20
		 and IsSpellKnown(alracial[i])
		 and ni.spell.available(alracial[i]) then 
					ni.spell.cast(alracial[i])
					return true
				end
			end
		end,
-----------------------------------
	["使用工程手套"] = function()
		if ni.player.slotcastable(10)
		 and ni.player.slotcd(10) == 0
		 and data.CDsaverTTD("target")
		 and ( ni.vars.combat.cd or ni.unit.isboss("target") )
		 and ni.spell.valid("target", 49052) then
			ni.player.useinventoryitem(10)
			return true
		end
	end,
-----------------------------------
	["饰品"] = function()
		if ( ni.vars.combat.cd or ni.unit.isboss("target") )
		 and ni.player.slotcastable(13)
		 and ni.player.slotcd(13) == 0
		 and data.CDsaverTTD("target")
		 and ni.spell.valid("target", 49052) then
			ni.player.useinventoryitem(13)
		else
		 if ( ni.vars.combat.cd or ni.unit.isboss("target") )
		 and ni.player.slotcastable(14)
		 and ni.player.slotcd(14) == 0 
		 and data.CDsaverTTD("target")
		 and ni.spell.valid("target", 49052) then
			ni.player.useinventoryitem(14)
			return true
			end
		end
	end,
-----------------------------------
	["威慑"] = function()
		local value, enabled = GetSetting("deterrence");
		if enabled
		 and ni.player.hp() < value
		 and ni.spell.available(19263)
		 and not ni.player.buff(19263) then
			ni.spell.cast(19263)
			return true
		end
	end,
-----------------------------------
	["摔绊"] = function()
		if ni.player.distance("target") < 2
		 and not ni.unit.debuff("target", 2974)
		 and ni.spell.available(2974)
		 and ni.spell.valid("target", 53339, true, true) then
			ni.spell.cast(2974, "target")
			return true
		end
	end,
-----------------------------------
	["乱射"] = function()
		if ni.vars.combat.aoe
		 and not ni.player.ismoving()
		 and ni.spell.available(58434) then
			ni.spell.castat(58434, "target")
			return true
		end
	end,
-----------------------------------
	["冰冻之箭"] = function()
		if ni.rotation.custommod()
		 and ni.spell.available(60192) then
			ni.spell.castat(60192, "target")
			return true
		end
	end,
-----------------------------------
	["急速射击"] = function()
		if ( ni.vars.CD or ni.unit.isboss("target") )
		 and not ni.player.buff(3045)
		 and ni.player.buff(61847)
		 and ni.spell.available(3045)
		 and data.CDsaverTTD("target")
		 and ni.spell.valid("target", 49045) then
			ni.spell.cast(3045)
			return true
		end
	end,
-----------------------------------
	["宠物：狂野召唤"] = function()
		if ( ni.vars.CD or ni.unit.isboss("target") )
		 and IsSpellKnown(53434, true)
		 and data.CDsaverTTD("target")
		 and GetSpellCooldown(53434) == 0 then
			ni.spell.cast(53434)
			return true
		end
	end,
-----------------------------------
	["宠物：凤凰之心"] = function()
		if ( ni.vars.CD or ni.unit.isboss("target") )
		 and IsSpellKnown(55709, true)
		 and GetSpellCooldown(55709) == 0 then
			ni.spell.cast(55709)
			return true
		end
	end,
-----------------------------------
	["准备就绪"] = function()
		if ( ni.vars.CD or ni.unit.isboss("target") )
		 and not ni.player.buff(3045)
		 and ni.spell.cd(3045) ~= 0
		 and ni.spell.cd(3045) >= 10
		 and ni.spell.cd(53209) ~= 0
		 and ni.spell.cd(49050) ~= 0
		 and ni.player.buff(61847)
		 and ni.spell.available(23989)
		 and data.CDsaverTTD("target")
		 and ni.spell.valid("target", 49052, true, true) then
			ni.spell.cast(23989)
			return true
		end
	end,
-----------------------------------
	["杀戮命令"] = function()
		if ( ni.vars.CD or ni.unit.isboss("target") )
		 and ni.unit.exists("playerpet")
		 and ni.spell.available(34026)
		 and ni.spell.valid("target", 49045) then
			ni.spell.cast(34026)
			return true
		end
	end,
-----------------------------------
	["误导"] = function()
		local tank = ni.tanks()
		if ( ni.unit.threat("player") >= 2
		 or ni.vars.CD or ni.unit.isboss("target") )
		 and ni.spell.available(34477) then
		if ni.unit.exists("focus")		 
		 and not UnitIsDeadOrGhost("focus")
		 and ni.spell.valid("focus", 34477, false, true, true) then
			ni.spell.cast(34477, "focus")
			data.hunter.LastMD = GetTime()
			return true
		else 
		if not ni.unit.exists("focus")
		 and not ni.unit.exists(tank)
		 and ni.unit.exists("playerpet")
		 and not UnitIsDeadOrGhost("playerpet")
		 and ni.spell.valid("playerpet", 34477, false, true, true) then
			ni.spell.cast(34477, "playerpet")
			data.hunter.LastMD = GetTime()
			return true
		else
		if ni.unit.exists(tank)
		 and data.youInInstance() 
		 and ni.spell.valid(tank, 34477, false, true, true) then
			ni.spell.cast(34477, tank)
			data.hunter.LastMD = GetTime()
			return true
					end
				end
			end
		end
	end,
-----------------------------------
	["假死"] = function()
		local _, enabled = GetSetting("feign");
		if enabled
		 and ni.unit.threat("player", "target") >= 2
		 and ni.unit.exists("focus")
		 and ni.spell.available(5384)
		 and not ni.spell.available(34477)
		 and GetTime() - data.hunter.LastMD > 3
		 and ni.spell.available(5384) then
			ni.spell.cast(5384)
			return true
		end
	end,
-----------------------------------
	["猫鼬撕咬"] = function()
		if ni.spell.available(53339)
		 and ni.spell.available(48996)
		 and ni.spell.valid("target", 53339, true, true) then
			ni.spell.cast(53339, "target")
			return true
		end
	end,
-----------------------------------
	["猛禽一击"] = function()
		if ni.spell.available(48996, true)
		 and ni.spell.valid("target", 53339, true, true) then
			ni.spell.cast(48996, "target")
			return true
		end
	end,
-----------------------------------
	["致命射击"] = function()
		if (ni.unit.hp("target") <= 20
		 or IsUsableSpell(GetSpellInfo(61006)))
		 and ni.player.buff(61847)
		 and ni.spell.available(61006)
		 and ni.spell.valid("target", 61006, true, true) then
			ni.spell.cast(61006, "target")
			return true
		end
	end,
-----------------------------------
	["多重射击（AoE）"] = function()
		if ActiveEnemies() >= 2
		 and ni.spell.available(49048)
		 and ni.spell.valid("target", 49048, true, true) then
			ni.spell.cast(49048, "target")
			return true
		end
	end,
-----------------------------------
	["毒蛇钉刺"] = function()
		local serpstring = data.hunter.serpstring()
		if ( not serpstring or (serpstring <= 2))	 
		 and ni.spell.available(49001)
		 and ni.spell.valid("target", 49001, true, true) then
			ni.spell.cast(49001, "target")
			return true
		end
	end,
-----------------------------------
	["奇美拉射击"] = function()
		local serpstring = data.hunter.serpstring()
		local viperstring = data.hunter.viperstring()
		local scorpstring = data.hunter.scorpstring()
		if ni.spell.available(53209)
		 and ( serpstring or viperstring or scorpstring )
		 and ni.spell.valid("target", 53209, true, true) then
			ni.spell.cast(53209, "target")
			return true
		end
	end,
-----------------------------------
	["瞄准射击"] = function()
		if ni.spell.available(49050)
		 and ni.spell.valid("target", 49050, true, true) then
			ni.spell.cast(49050, "target")
			return true
		end
	end,
-----------------------------------
	["奥术射击"] = function()
		if GetCombatRating(25) < 350
		 and ni.spell.available(49045)
		 and ni.spell.valid("target", 49045, true, true) then
			ni.spell.cast(49045, "target")
			return true
		end
	end,
-----------------------------------
	["稳固射击"] = function()
		if not ni.player.ismoving()
		 and ni.spell.cd(53209)
		 and ni.spell.cd(49050)
		 and ni.spell.available(49052)
		 and ni.spell.valid("target", 49052, true, true) then
			ni.spell.cast(49052, "target")
			return true
		end
	end,
-----------------------------------	
	["沉默射击（打断）"] = function()
		local _, enabled = GetSetting("autointerrupt")
		if enabled
		 and ni.spell.shouldinterrupt("target")
		 and ni.spell.available(34490)
		 and GetTime() -  data.LastInterrupt > 9
		 and ni.spell.valid("target", 34490, true, true)  then
			ni.spell.castinterrupt("target")
			data.LastInterrupt = GetTime()
			return true
		end
	end,
-----------------------------------	
	["宁神射击"] = function()
		if ni.unit.bufftype("target", "Enrage|Magic")
		 and ni.spell.available(19801)
		 and ni.spell.valid("target", 19801, true, true) then
			ni.spell.cast(19801, "target")
			return true
		end
	end,
-----------------------------------
	["恐吓野兽（自动使用）"] = function()
		local _, enabled = GetSetting("scare")
		if enabled 
		 and ni.unit.exists("target")
		 and ni.spell.available(14327)
		 and UnitCanAttack("player", "target") then
		 table.wipe(enemies);
		  enemies = ni.unit.enemiesinrange("player", 25)
		  local dontScare = false
		  for i = 1, #enemies do
		   local tar = enemies[i].guid; 
		   if (ni.unit.creaturetype(enemies[i].guid) == 1 
		    or ni.unit.aura(enemies[i].guid, 2645)
			or ni.unit.aura(enemies[i].guid, 768)
			or ni.unit.aura(enemies[i].guid, 5487)
			or ni.unit.aura(enemies[i].guid, 9634))
		    and ni.unit.debuff(tar, 14327, "player") then
			dontScare = true
			break
		end
        end
		if not dontScare then
		 for i = 1, #enemies do
		 local tar = enemies[i].guid; 
		  if (ni.unit.creaturetype(enemies[i].guid) == 1 
		   or ni.unit.aura(enemies[i].guid, 2645)
		   or ni.unit.aura(enemies[i].guid, 768)
		   or ni.unit.aura(enemies[i].guid, 5487)
		   or ni.unit.aura(enemies[i].guid, 9634))
		   and not ni.unit.isboss(tar)
		   and not ni.unit.debuffs(tar, "23920||35399||69056", "EXACT")
		   and not ni.unit.debuff(tar, 14327, "player")
		   and ni.spell.valid(enemies[i].guid, 14327, false, true, true)
		   and GetTime() - data.hunter.LastScare > 1.5 then
				ni.spell.cast(14327, tar)
				data.hunter.LastScare = GetTime()
                        return true
					end
				end
			end
		end
	end,
-----------------------------------
	["窗口提示"] = function()
		if not popup_shown then
		ni.debug.popup("射击猎人 v26.12.03.0068",
			"欢迎使用射击猎人配置！技术支持与更多内容请加 QQ > 285645197.\n\n--功能说明--\n-使用乱射请配置 AoE 开关键。\n-设置焦点目标以使用误导和假死。\n-使用冰冻之箭请配置自定义修饰键，按住该键即可施放。\n-为获得更好的体验，请将宠物设为被动型。");
		popup_shown = true;
		end
	end,
}

	ni.bootstrap.profile("Mark_DarhangeR", queue, abilities, OnLoad, OnUnLoad);
else
    local queue = {
        "Error",
    }
    local abilities = {
        ["Error"] = function()
            ni.vars.profiles.enabled = false;
            if build > 30300 then
              ni.frames.floatingtext:message("此配置仅适用于 WotLK 3.3.5a！抱歉！")
            elseif data == nil then
              ni.frames.floatingtext:message("数据文件缺失或已损坏！");
            end
        end,
    }
    ni.bootstrap.profile("Mark_DarhangeR", queue, abilities);
end