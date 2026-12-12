local function GetGroupMemberHealth()
        local playerunit = "player"
        local playerhealth = UnitHealth("player")
        local playerhealthmax = UnitHealthMax("player")
        local playerhealthpercent = math.floor((playerhealth / playerhealthmax) * 100)
        local distance = math.random(1,39)
        local results = {};
        local numPartyMembers = GetNumPartyMembers()
        local numRaidMembers = GetNumRaidMembers()
        local groupType = numRaidMembers > 0 and "raid" or numPartyMembers > 0 and "party" or false
        local groupSize = groupType == "raid" and numRaidMembers or groupType == "party" and numPartyMembers or 0
    
        if not UnitInRaid() then
            if not UnitIsDeadOrGhost("player") then
                table.insert(results, { unit = playerunit, hp = playerhealthpercent, currenthp = playerhealth, maxhp = playerhealthmax, distance = distance})
            end
        end
        if groupSize > 0 then
                for i = 1, groupSize do
                        local unit = ((numRaidMembers >= 1 and "raid" .. i ) or "party") .. i
                        local d = ni.unit.distance("player", unit)
                        local distance = d ~= nil and d < 40 and d
                        local name = GetUnitName(unit)
                        local health = UnitHealth(unit)
                        local maxHealth = UnitHealthMax(unit)
                        local percent = math.floor((health / maxHealth) * 100)
                        if UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) and distance then
                                table.insert(results,{unit = unit, hp = percent, currenthp = health, maxhp = maxHealth, distance = distance})
                        end
                end
        end
        table.sort(results, function(a, b) return a.hp < b.hp end)
        return results;
    end
    local ally = {};

    local queue = {
        "test",
    }

    local abilities = {
        ["test"] = function()
            local ally = GetGroupMemberHealth()
            for i, v in ipairs(ally) do
            print("Member : # ".. i .. " Unit: "..v.unit .. "  Percent: " .. v.hp .. " " .. "HP Current / Max: " .. v.currenthp .. " / ".. v.maxhp .. " Distance: " .. v.distance)
            end
        end,
}
ni.bootstrap.profile("test_get_members", queue, abilities)