local quemode = "none"
local pve = {
    "pve",
}

local pvp = {
    "pvp",

}

local abilities = {
    ["pve"] = function()
        print("模式 PVE >>>")
    end,
    ["pvp"] = function()
        print("模式 P.K >>>")
    end,
}

local queue = function()
    if ni.unit.exists("target") then
        if not quemode == "pve" then
            quemode = "pve"
        end
        return pve
    else
        if not ni.unit.exists("target") then
            if not quemode == "pvp" then
                quemode = "pvp"
            end
            return pvp
        end
    end
end
ni.bootstrap.profile("test", queue, abilities)