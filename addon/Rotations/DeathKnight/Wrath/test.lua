local data = ni.utils.require("data")
local skills = ni.utils.require("skills")
local items = {
    settingsfile = "test.xml",
    callback = GUICallback,
    {type = "title", text = "tests"},
    {type = "separator"},
    {
      type = "entry",
      text = "|cffFFFF00-- 基本选项 --",
      tooltip = "  传染雕文 (刷新目标疫病时间)\n  湮灭雕文\n  冰霜打击雕文\n  活力之握雕文(小)\n  黑锋之门雕文(小)\n  活力分流雕文(小)"
    },
    {type = "separator"},
    {type = "entry", text = skills.DeathStrike.iconname .. " |cffc1eeff巫妖王", tooltip = "当生命值低于设置百分比。", enabled = true, value = 50, width = 50, key = "deathstrike"},
    {type = "separator"},
    {type = "iconradio",
      key = "kmp",
      single = false,-- 单选模式 false 多选模式
      options = {
        { id = 1, text = skills.Obliterate.iconname, tooltip = "KM 消耗优先：湮灭 > 冰霜打击", selected = true },
        { id = 2, text = skills.HowlingBlast.iconname, tooltip = "KM 消耗优先：凛风冲击(无消耗) > 湮灭 > 冰霜打击", selected = false  },
        { id = 3, text = skills.FrostStrike.iconname, tooltip = "KM 消耗优先：冰霜打击", selected = false  },
        { id = 4, text = skills.Obliterate.iconname, tooltip = "KM 消耗优先：湮灭 > 冰霜打击", selected = true },
        { id = 5, text = skills.Obliterate.iconname, tooltip = "KM 消耗优先：湮灭 > 冰霜打击", selected = true },

      },
    },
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
                  return opt.id
              end
          end
        else
          local result = {}
          for i, opt in ipairs(v.options) do
              result[i] = opt.selected
          end
          return result
        end
      end
    end
end
  
local function GUICallback(key, item_type, value)
    if item_type == "enabled" then
      enables[key] = value
    elseif item_type == "value" then
      values[key] = value
    elseif item_type == "input" then
      inputs[key] = value
    elseif item_type == "menu" then
      menus[key] = value
    end
end

local function OnLoad()
    ni.GUI.AddFrame("test", items)
  end
local function OnUnLoad()
    ni.GUI.DestroyFrame("test")
  end

local queue = {
    "test",
}

local abilities = {
    ["test"] = function()
      local spell = GetSetting("kmp")
      if spell and type(spell) ~= "table" then
          print("已选择： " .. spell)
      end
      if type(spell) == "table" then
        -- 优化的循环：使用pairs遍历
        for index, enabled in pairs(spell) do 
          local status = enabled and "已启用" or "未启用"
          print("技能： " .. index .. " " .. status)
        end
      end
    end,
  }

  ni.bootstrap.profile("test", queue, abilities, OnLoad, OnUnLoad)