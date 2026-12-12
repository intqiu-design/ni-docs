local group1 = {}
local group2 = {}
local group3 = {}
local group4 = {}
local group5 = {}
--自定义函数 获得团队里的小队信息 参数：g 1-5队 d 是距离检测
local function GetGroup(g,d)
	table.wipe(group1);
	table.wipe(group2);
	table.wipe(group3);
	table.wipe(group4);
	table.wipe(group5);
	-- 遍历25人团队的每个成员
	for i = 1, 25 do
		local unit = "raid" .. i
		-- 检查成员是否在线、未死亡，并且在40码范围内
		local distance = ni.unit.distance("player", unit)
		if UnitInRaid("player")
		 and UnitExists(unit)
		 and UnitIsConnected(unit) 
		 and not UnitIsDeadOrGhost(unit)
		 and distance 
		 and distance <= d then
			local _, _, subgroup = GetRaidRosterInfo(i)
			-- 获取成员的血量百分比
			local health = UnitHealth(unit)
			local maxHealth = UnitHealthMax(unit)
			local healthPercentage = math.floor((health / maxHealth) * 100)
			-- 根据小队号将成员及其血量百分比添加到相应的表中
			local memberInfo = {
				unit = unit,
				name = UnitName(unit),
				hp = healthPercentage
			}
			--根据获得的 小队号码 将队员信息分类到各个小队表中
			if subgroup == 1 then
				table.insert(group1, memberInfo)
			elseif subgroup == 2 then
				table.insert(group2, memberInfo)
			elseif subgroup == 3 then
				table.insert(group3, memberInfo)
			elseif subgroup == 4 then
				table.insert(group4, memberInfo)
			elseif subgroup == 5 then
				table.insert(group5, memberInfo)
			end
		end
	end
	--将小队的信息表返回 1-5队
	if g == 1 then
		table.sort(group1,function(a,b)
			return a.hp < b.hp
		end)
		return group1
	elseif g == 2 then
		table.sort(group2,function(a,b)
			return a.hp < b.hp
		end)
		return group2
	elseif g == 3 then
		table.sort(group3,function(a,b)
			return a.hp < b.hp
		end)
		return group3
	elseif g == 4 then
		table.sort(group4,function(a,b)
			return a.hp < b.hp
		end)
		return group4
	elseif g == 5 then
		table.sort(group5,function(a,b)
			return a.hp < b.hp
		end)
		return group5
	else
		return false
	end
end




--计算小队成员掉血人数， 参数 g, 小队, health 血量低于多少
local function lowCount(g, h)
	local members = GetGroup(g,45) --注意 写距离 50
		-- 初始统计
	local lowHPCount = 0

	-- 遍历成员表
	for _, member in pairs(members) do
		if member.hp < h then
			lowHPCount = lowHPCount + 1;
		end
	end
	return lowHPCount;
end



--计算小队平均生命值并返回数值  参数 g 为小队号码
local function average(g)
	if g and g == 1 then
		table.wipe(group1)
		members = GetGroup(g,45)
		count = #group1
	elseif g and g == 2 then
		table.wipe(group2)
		members = GetGroup(g,45)
		count = #group2
	elseif g and g == 3 then
		table.wipe(group3)
		members = GetGroup(g,45)
		count = #group3
	elseif g and g == 4 then
		table.wipe(group4)
		members = GetGroup(g,45)
		count = #group4
	elseif g and g == 5 then
		table.wipe(group5)
		members = GetGroup(g,45)
		count = #group5
	else
		return false
	end
	local average = 0;
	for i = 1, count do
		average = average + members[i].hp;
	end
	return average/count;
end;



local queue = {
	"获取小队·平均血量范例",
	"治疗祷言",
}

if IsUsableSpell("符文打击") --确定符文打击可以用（闪避 招架了）
	and ni.spell.available("符文打击") --技能可以施放检测
	and not IsCurrentSpell("符文打击") --技能正在施放检测
	and IsSpellInRange("暗影打击", "target") --距离检测 因为暗影打击 超出近战距离变红色 所以用暗影打击检测
	then
	ni.spell.cast("符文打击", "target")
	return true
end

local abilities = {
-------------------------------------------------------------------------------------------------------------------------------
    ["获取小队·平均血量范例"] = function() --获取小队平均血量范例 当前以1小队为例。
        table.wipe(group1) --在获得新数据表之前 清除上次遗留的数据！
        local group1 = GetGroup(1,45) -- 根据写的函数， 1是小队号码，45是距离
        -- 打印每个小队的成员列表及其血量百分比
		print("|cffd62828小队 1 |r: "..#group1.." 人\n----------------------------")
        if #group1 > 0 then
            for i = 1, #group1 do
                print("|cfff77f00"..group1[i].name .. "|r  |cff3a86ff"..group1[i].unit.."|r  |cff06d6a0" .. group1[i].hp .. "|r%")
            end
        else
            print("|cffd62828小队 1 无人！|r\n----------------------------")
        end
    end,
-------------------------------------------------------------------------------------------------------------------------------
	["治疗祷言"] = function()
		local averageHP = average(1) --自己写的函数计算小队平均血量 1为第1小队号码
        print("|cfff15bb5平均血量：|cff06d6a0" .. math.floor(averageHP) .. "|r%\n----------------------------") --打印测试 当前平均血量百分比。
        if averageHP < 75 then -- 如果平均血量小于75% 也就是小队1的平均血量
			--检测施法， 对group1[1].unit目标施放 治疗祷言， 数组 [1] 的目标 是最低血量的， 因为我们在函数里将小队的血量从低到高做了排序。
            if ni.spell.available("治疗祷言")
            and ni.spell.valid(group1[1].unit, "治疗祷言", false, false, true) then
                ni.spell.cast("治疗祷言", group1[1].unit) --对最低血量的目标施放治疗祷言 如果是检测2队平均血 施放给2队 group2[1].unit 
                return true
            end
        end
		local counts = lowCount(1,90);
		print("掉血人数：".. counts)
	end,
-------------------------------------------------------------------------------------------------------------------------------
}
ni.bootstrap.profile("获取小队·平均血量范例", queue, abilities);