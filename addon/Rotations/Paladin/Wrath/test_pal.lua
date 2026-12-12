local a = {
    "Pause",
    "test_",
}
local b = {
    ["Pause"] = function()
        if IsMounted()
        or UnitInVehicle("player")
        or ni.player.buff(430)
        or ni.player.buff(433)
        or ni.player.issilenced()
        or ni.player.isconfused()
		or ni.player.isfleeing()
        or ni.player.isstunned()
        or ni.player.iscasting()
        or ni.player.ischanneling()
        or UnitIsDeadOrGhost("player")
		or IsLeftShiftKeyDown() then
            return true
        end
    end,
    ["test_"] = function ()
        if not ni or not ni.main then
    print("|cFFFF0000[debug] ni 未注入或 ni.main 未加载|r")
    return
end

local f = ni.main.main
if not f then
    print("|cFFFF0000[debug] ni.main.main 为空,主菜单 frame 未创建|r")
    return
end

print("|cff00CED1===== ni 主菜单诊断 =====|r")
print("IsShown: " .. tostring(f:IsShown()))
print("IsVisible: " .. tostring(f:IsVisible()))
print("Strata: " .. tostring(f:GetFrameStrata()) .. "  Level: " .. tostring(f:GetFrameLevel()))
print("Alpha: " .. tostring(f:GetAlpha()))
local p, rel, _, x, y = f:GetPoint()
print("Point: " .. tostring(p) .. " -> " .. tostring(rel) .. "  x=" .. tostring(x) .. " y=" .. tostring(y))

-- 锚点相对对象是 WorldFrame?DragonUI nameplates clamp 会把 WorldFrame 拉高 50 倍
if rel then
    local isWF = (rel == WorldFrame) or (rel.GetName and rel:GetName() == "WorldFrame")
    print("Anchored to WorldFrame: " .. tostring(isWF))
    if isWF then
        local w, h = WorldFrame:GetSize()
        print("WorldFrame size: " .. tostring(w) .. "x" .. tostring(h) .. "  (原生高度应为 768/1080;若 ~50 倍即为被 DragonUI 拉高)")
        print("WorldFrame top: " .. tostring(WorldFrame:GetTop()) .. "  bottom: " .. tostring(WorldFrame:GetBottom()))
    end
end

-- 屏幕位置:top/bottom 在屏幕内才算可见
local top, bottom, left, right = f:GetTop(), f:GetBottom(), f:GetLeft(), f:GetRight()
print("Frame bounds: top=" .. tostring(top) .. " bottom=" .. tostring(bottom) ..
      " left=" .. tostring(left) .. " right=" .. tostring(right))
local sw, sh = GetScreenWidth(), GetScreenHeight()
print("Screen: " .. tostring(sw) .. "x" .. tostring(sh))
if top and bottom then
    if bottom > sh or top < 0 or left and (left > sw or right < 0) then
        print("|cffff3c3c结论: 主菜单在屏幕外!锚点/坐标被外部改变。|r")
    elseif f:IsShown() and f:IsVisible() and f:GetAlpha() > 0.5 then
        print("|cff00ff00结论: 主菜单显示正常(若仍看不见,可能被更高层帧遮挡)。|r")
    else
        print("|cffffd751结论: 主菜单已 Show 但 alpha/可见性异常。|r")
    end
end

-- 对照组:F1 的 profile GUI(gui.lua)锚在 UIParent TOP
if ni.GUI then
    print("ni.GUI (F1 profile UI) IsVisible: " .. tostring(ni.GUI:IsVisible()) ..
          "  strata: " .. tostring(ni.GUI:GetFrameStrata()))
end
print("|cff00CED1===== 诊断结束 =====|r")
    end
}
ni.bootstrap.profile("test_pal", a, b)