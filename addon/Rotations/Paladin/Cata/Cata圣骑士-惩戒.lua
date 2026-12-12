local data = ni.utils.require("data")
local spells = ni.utils.require("skills")
local enemies = {}
local build = select(4, GetBuildInfo());
local cata = build == 40300 or false;
local level = UnitLevel("player")
if cata and data and spells then
    AntiAFKTime = 0;
    local delayprint = 0;
    local selectedJudgement;
    local item = {
        food = GetSpellInfo(433),
        drink = {a = GetSpellInfo(27089), b = GetSpellInfo(43183)},
        runicmanapotion = GetItemInfo(33448)
    }

    local isON = {
        ["自动圣印"] = true,
        ["自动祝福"] = true,
        ["自动光环"] = true,
    }

    local Val = {
        
    }

    local inputs = {}

    local menus = {

    }

    local function GUICallback(key, item_type, value)
        if item_type == "enabled" then
            isON[key] = value
        elseif item_type == "value" then
            Val[key] = value
        elseif item_type == "input" then
            inputs[key] = value
        elseif item_type == "menu" then
            menus[key] = value
        end
    end
    
    local items = {
        settingsfile = "Cata圣骑士-惩戒.xml",
        callback = GUICallback,
        {type = "title", text = "|cffffd751惩戒|r·|cfffab2ea圣骑士|r 作者:|cff51d6ff君莫笑|r 版本:|cff51d6ffV.68|r"},
        {type = "separator"},
        {type = "entry", text = "|cffef2d56自动圣印|r |cfff6f930单选", enabled = isON["自动圣印"], key = "自动圣印"},
        {type = "iconradio",
            key = "圣印",
            single = true,-- 单选模式 false 多选模式
            options = {
                { id = 1, text = ni.spell.icon(spells.SealofTruth.id, 20, 20), tooltip = "真理圣印", selected = true, value = spells.SealofTruth.name},
                { id = 2, text = ni.spell.icon(spells.SealofInsight.id, 20, 20), tooltip = "洞察圣印", selected = false, value = spells.SealofInsight.name},
                { id = 3, text = ni.spell.icon(spells.SealofRighteousness.id, 20, 20), tooltip = "正义圣印", selected = false, value = spells.SealofRighteousness.name},
                { id = 4, text = ni.spell.icon(spells.SealofJustice.id, 20, 20), tooltip = "公正圣印", selected = false, value = spells.SealofJustice.name},
            },
        },
        {type = "separator"},
        {type = "entry", text = "|cffef2d56自动祝福|r |cfff6f930单选", enabled = isON["自动祝福"], key = "自动祝福"},
        {type = "iconradio",
            key = "祝福",
            single = true,-- 单选模式 false 多选模式
            options = {
                { id = 1, text = ni.spell.icon(spells.BlessingofMight.id, 20, 20), tooltip = "力量祝福", selected = true, value = spells.BlessingofMight.name},
                { id = 2, text = ni.spell.icon(spells.BlessingofKings.id, 20, 20), tooltip = "王者祝福", selected = false, value = spells.BlessingofKings.name},
            },
        },
        {type = "separator"},
        {type = "entry", text = "|cffef2d56自动光环|r |cfff6f930单选", enabled = isON["自动光环"], key = "自动光环"},
        {type = "iconradio",
            key = "光环",
            single = true,-- 单选模式 false 多选模式
            options = {
                { id = 1, text = ni.spell.icon(spells.DevotionAura.id, 20, 20), tooltip = "虔诚光环", selected = false, value = spells.DevotionAura.name},
                { id = 2, text = ni.spell.icon(spells.ConcentrationAura.id, 20, 20), tooltip = "专注光环", selected = false, value = spells.ConcentrationAura.name},
                { id = 3, text = ni.spell.icon(spells.RetributionAura.id, 20, 20), tooltip = "惩戒光环", selected = true, value = spells.RetributionAura.name},
            },
        },
        {type = "separator"},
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
            if v.type == "iconradio" and v.key ~= nil and v.key == name then
                if v.single then
                    for _, opt in ipairs(v.options) do
                        if opt.selected then
                            return opt.value
                        end
                    end
                else
                    local result = {}
                    for _, opt in ipairs(v.options) do
                        table.insert(result, {id = opt.id, selected = opt.selected, value = opt.value})
                    end
                    return result
                end
            end
        end
    end
    

    local function OnLoad()
        ni.GUI.AddFrame("Cata圣骑士-惩戒", items)
    end
    local function OnUnload()
        ni.GUI.DestroyFrame("Cata圣骑士-惩戒")
    end

    local queue = {
        "暂停",
        "圣印祝福光环",
        "输出",
    }

    local abilities = {
        ["暂停"] = function()
			if
				IsMounted() or UnitIsDeadOrGhost("player") or not UnitExists("target") or UnitIsDeadOrGhost("target") or
					(UnitExists("target") and not UnitCanAttack("player", "target"))
			 then
				return true
			end
		end,
        ["圣印祝福光环"] = function()
            if isON["自动圣印"] then
                local seal = GetSetting("圣印")
                if not ni.player.buff(seal) and not ni.spell.gcd() then
                    ni.spell.cast(seal)
                    return true
                end
            end
            if isON["自动祝福"] then
                local bless = GetSetting("祝福")
                if not ni.player.buff(bless) and not ni.spell.gcd() then
                    ni.spell.cast(bless)
                    return true
                end
            end
            if isON["自动光环"] then
                local aura = GetSetting("光环")
                if not ni.player.buff(aura) and not ni.spell.gcd() then
                    ni.spell.cast(aura)
                    return true
                end
            end
        end,
        -------------------------------------------------------------------
        ["输出"] = function()
            -- 获取当前目标
            if not ni.unit.exists("target") then
                return
            end
            
            -- 获取神圣能量
            local holyPower = UnitPower("player", 9)
            
            -- 检查目标类型（恶魔/亡灵）
            local isDemonOrUndead = ni.unit.creaturetype("target") == 3 or ni.unit.creaturetype("target") == 6
            
            -- 检查是否有战争艺术buff
            local hasArtofWar = ni.player.buff(spells.TheArtofWar.name)
            
            -- 检查是否有神圣意志buff
            local hasDivinePurpose = ni.player.buff(spells.DivinePurpose.name)
            
            -- 检查是否在近战范围内
            local isInMeleeRange = ni.unit.distance("player","target") <= 5
            
            -- 检查是否激活了复仇之怒
            local hasAvengingWrath = ni.player.buff("复仇之怒") or ni.player.buff("Avenging Wrath")
            
            -- 神圣能量达到3点时的优先级
            if holyPower >= 3 then
                -- 1. 施放并刷新异端裁决
                if ni.spell.available(spells.Inquisition.name) and (not ni.player.buff(spells.Inquisition.name) or ni.player.buffremaining(spells.Inquisition.name) < 5) then
                    if ni.spell.cast(spells.Inquisition.name, "target") then
                        return true
                    end
                end
                
                -- 对恶魔/亡灵敌人的特殊处理
                if isDemonOrUndead then
                    -- 驱邪术优先级提升到圣殿骑士裁决之前
                    if ni.spell.available(spells.Exorcism.name) and (hasArtofWar or not isInMeleeRange) then
                        if ni.spell.cast(spells.Exorcism.name, "target") then
                            return true
                        end
                    end
                    
                    -- 圣殿骑士裁决
                    if ni.spell.available(spells.TemplarsVerdict.name) then
                        if ni.spell.cast(spells.TemplarsVerdict.name, "target") then
                            return true
                        end
                    end
                else
                    -- 普通敌人优先级
                    -- 有神圣意志时优先使用圣殿骑士裁决
                    if hasDivinePurpose and ni.spell.available(spells.TemplarsVerdict.name) then
                        if ni.spell.cast(spells.TemplarsVerdict.name, "target") then
                            return true
                        end
                    end
                    
                    -- 驱邪术（战争艺术触发或远程）
                    if ni.spell.available(spells.Exorcism.name) and (hasArtofWar or not isInMeleeRange) then
                        if ni.spell.cast(spells.Exorcism.name, "target") then
                            return true
                        end
                    end
                    
                    -- 圣殿骑士裁决
                    if ni.spell.available(spells.TemplarsVerdict.name) then
                        if ni.spell.cast(spells.TemplarsVerdict.name, "target") then
                            return true
                        end
                    end
                end
            else
                -- 低于3神圣能量时的优先级
                -- 十字军打击
                if ni.spell.available(spells.CrusaderStrike.name) and isInMeleeRange then
                    ni.spell.cast(spells.CrusaderStrike.name, "target")
                end
                
                -- 有神圣意志时使用圣殿骑士裁决
                if hasDivinePurpose and ni.spell.available(spells.TemplarsVerdict.name) then
                    ni.spell.cast(spells.TemplarsVerdict.name, "target")
                end
                
                -- 对恶魔/亡灵敌人的驱邪术优先级提升
                if isDemonOrUndead and ni.spell.available(spells.Exorcism.name) then
                    ni.spell.cast(spells.Exorcism.name, "target")
                end
                
                -- 普通敌人的驱邪术（战争艺术触发或远程）
                if not isDemonOrUndead and ni.spell.available(spells.Exorcism.name) and (hasArtofWar or not isInMeleeRange) then
                    if ni.spell.cast(spells.Exorcism.name, "target") then
                        return true
                    end
                end
                
                -- 愤怒之锤（目标生命值低于20%或激活复仇之怒）
                if ni.spell.available(spells.HammerofWrath.name) and (ni.unit.hp("target") < 20 or hasAvengingWrath) then
                    if ni.spell.cast(spells.HammerofWrath.name, "target") then
                        return true
                    end
                end
                
                -- 审判
                if ni.spell.available(spells.Judgement.name) then
                    if ni.spell.cast(spells.Judgement.name, "target") then
                        return true
                    end
                end
                
                -- 神圣愤怒
                if ni.spell.available(spells.HolyWrath.name) then
                    if ni.spell.cast(spells.HolyWrath.name, "target") then
                        return true
                    end
                end
                
                -- 奉献
                if ni.spell.available(spells.Consecration.name) and isInMeleeRange then
                    if ni.spell.cast(spells.Consecration.name, "target") then
                        return true
                    end
                end
            end
        end,
        -------------------------------------------------------------------
        ["爆发"] = function()

        end,
        -------------------------------------------------------------------

    }
    ni.bootstrap.profile("Cata圣骑士-惩戒", queue, abilities, OnLoad, OnUnload)
else
    local queue = {
        "错误"
    }
    local abilities = {
        ["错误"] = function()
            ni.vars.profiles.enabled = false
            if not cata then
                ni.frames.floatingtext:message("Sorry! support Cataclysm 4.3.4:15595 only.")
            elseif data == nil then
                ni.frames.floatingtext:message("Sorry! data file error or missing.")
            elseif spells == nil then
                ni.frames.floatingtext:message("Sorry! skills file error or missing.")
            end
        end
    }
    ni.bootstrap.profile("Cata圣骑士-惩戒", queue, abilities)
end
