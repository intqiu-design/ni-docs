local queue = {
    "走到背后",
}
local lastclick = 0;
local abilities = {
    ["走到背后"] = function()
        if ni.unit.exists("target") then
            targetX, targetY, targetZ, facing = ni.unit.info("target")
            vectorX = targetX - 2.5 * math.cos(facing)
            vectorY = targetY - 2.5 * math.sin(facing)
            vectorZ = targetZ
            if ni.unit.exists("target") 
            and UnitIsDeadOrGhost("target") then
                ni.player.runtext("/cleartarget")
                return
            end
            if ni.unit.exists("target") 
            and ni.unit.hpraw("target") > 0
            and not ni.player.ismoving()
            and UnitAffectingCombat("player") then
                ni.player.lookat("target")
            end
            if (ni.unit.distance("player", "target") > 0.7
            or ni.unit.isfacing("target","player"))
            and ni.unit.hpraw("target") > 0
            --and UnitCanAttack("player","target")
            and not UnitIsUnit("player","targettarget")
            and not ni.player.ismoving() then
                ni.player.moveto(vectorX, vectorY, vectorZ)
                lastclick = GetTime()
            end
--[[ 
            if UnitAffectingCombat("target")
            and not IsCurrentSpell(6603) then
                ni.spell.cast(6603)
            end
             ]]
        else
            if not ni.player.ismoving() and not ni.player.isfacing("target") then
                ni.player.lookat("target")
            end
        end
        if not ni.player.ismoving() and not ni.player.isfacing("target") then
            ni.player.lookat("target")
        end
    end,
}
ni.bootstrap.profile("ts", queue, abilities);