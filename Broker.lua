-- The entry for data broker displays, such as the plugins of EllesmereUI DataBars.
local ADDON, addon = ...

function addon.CreateBroker()
    LibStub("LibDataBroker-1.1"):NewDataObject(ADDON, {
        type = "launcher",
        label = "LayoutWarden",
        icon = "Interface\\AddOns\\" .. ADDON .. "\\icon.tga",
        OnClick = addon.LauncherClick,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("LayoutWarden", 1, 1, 1)
            addon.AddLauncherTooltip(tooltip)
        end,
    })
end
