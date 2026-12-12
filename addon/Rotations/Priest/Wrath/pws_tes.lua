
local a = {
    "tes",
    "tes1",
    
}
local b = {
    ["tes"] = function()
        local function getSpellPower()
            -- 盾吃“治疗强度”，3.3.5 下 GetSpellBonusHealing() 等价于治疗法强
            return GetSpellBonusHealing()
          end
          
          -- 终极两个 Rank 的基础吸收（3.3.5）
          -- Rank 14: spellID 48066, Base ≈ 2230
          -- Rank 13: spellID 48065, Base ≈ 1920
          local PWS_BASE = {
            [17]    = 44, -- R1
            [592]   = 88, -- R2
            [600]   = 158, -- R3
            [3747]  = 234, -- R4
            [6065]  = 301, -- R5
            [6066]  = 381, -- R6
            [10898] = 484, -- R7
            [10899] = 605, -- R8
            [10900] = 763, -- R9
            [10901] = 942, -- R10
            [25217] = 1125, -- R11
            [25218] = 1265, -- R12
            [48065] = 1920, -- R13（常见于 3.3.5）
            [48066] = 2230, -- R14（常见于 3.3.5）
            -- 低等级，看技能顺明自行补充： [spellID] = baseAbsorb,
          }
          
          -- 常见的最高 Rank 候选，从高到低
          local PWS_RANK_IDS = {48066, 48065, 25218, 25217, 10901, 10900, 10899, 10898, 6066, 3747, 600, 592, 17}
          
          local function getCurrentPWSBase()
            for i = 1, #PWS_RANK_IDS do
              local id = PWS_RANK_IDS[i]
              if IsSpellKnown(id) and PWS_BASE[id] then
                return PWS_BASE[id], id
              end
            end
            return nil, nil
          end
          
          -- 在天赋树里按名字查天赋点数（兼容中英文）
          -- tabIndex: 1=戒律 2=神圣 3=暗影（3.3.5）
          -- 思路2：按天赋顺序查找所需天赋，设第几个天赋取第几个加点值 从左至右从上至下数（1，8）：第一页 第8个天赋
          local function getTalentPointsByNum(tabIndex, Candidates)
            local num = GetNumTalents(tabIndex)
            for i = 1, num do
              local name, _, _, _, rank, maxRank = GetTalentInfo(tabIndex, Candidates)
              if Candidates == i then
                    return rank or 0, maxRank or 0
              end
            end
          end

          local function getImprovedPWSPoints()
            -- 强化真言术：盾：每点 +5% 吸收，最多 3 点
            return getTalentPointsByNum(1, 5)
          end
          
          local function getBorrowedTimePoints()
            -- 争分夺秒：每点 +0.08×SP 到盾量（5 点共 +0.40×SP）
            return getTalentPointsByNum(1, 28)
          end
          
          -- 计算真言术：盾吸收量（返回 数值, 详细分解）
          local function computePWSAbsorb()
            local base, spellID = getCurrentPWSBase()
            if not base then
              return nil, { error = "未能识别当前真言术：盾的基础吸收（须补全 PWS_BASE 表）" }
            end
          
            local sp = getSpellPower() or 0
          
            -- 法伤基础系数
            local baseCoef = 0.8068
          
            -- 天赋点数
            local impPts = getImprovedPWSPoints() or 0   -- 每点 +5% 吸收
            local btPts  = getBorrowedTimePoints() or 0  -- 每点 +0.08×SP
          
            -- 有效法伤贡献
            local spFromCoef = sp * baseCoef
            local spFromBT   = sp * (0.08 * btPts)
          
            -- 乘区：强化真言术：盾
            local multImp = 1 + 0.05 * impPts
          
            local raw = base + spFromCoef + spFromBT
            local absorb = math.floor(raw * multImp + 0.5) -- 四舍五入
          
            return absorb, {
              base = base,
              sp = sp,
              baseCoef = baseCoef,
              borrowedTimePts = btPts,
              improvedPWSPts = impPts,
              spFromCoef = spFromCoef,
              spFromBT = spFromBT,
              multImp = multImp,
              spellID = spellID
            }
          end
          local v, d = computePWSAbsorb(); if v then print("PW:S 吸收="..v) else print(d.error) end
    end,
    ["tes1"] = function()
        local around = ni.members.inrange("player", 15)
        print("附近队友 类型：" ..type(around) .. " 数量：" ..#around)
    end,
}

ni.bootstrap.profile("pws_tes", a, b)

-- 结果
-- local v, d = computePWSAbsorb(); if v then print("PW:S 吸收="..v) else print(d.error) end
