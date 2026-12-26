local _, addon = ...

local kiraTogglePending = false

local function GetExwindUI()
    local tools = _G.ExwindTools
    local ui = type(tools) == "table" and tools.UI
    if type(ui) == "table" and type(ui.IsEditModeActive) == "function"
        and type(ui.ToggleEditMode) == "function" then
        return ui
    end
end

local function GetExwindIssue()
    if GetExwindUI() then
        return nil
    end
    if not C_AddOns.IsAddOnLoaded("ExwindCore") then
        return "ExwindCore is not loaded."
    end
    return "Exwind edit-mode control is unavailable."
end

local function GetExwindMode()
    local ui = GetExwindUI()
    if ui then
        return ui:IsEditModeActive()
    end
end

local function GetBlizzardEditModeManager()
    if not C_AddOns.IsAddOnLoaded("Blizzard_EditMode") then
        local loaded, reason = C_AddOns.LoadAddOn("Blizzard_EditMode")
        if not loaded then
            return nil, "Could not load Blizzard Edit Mode: " .. tostring(reason)
        end
    end

    local manager = _G.EditModeManagerFrame
    if type(manager) ~= "table" then
        return nil, "Blizzard Edit Mode manager is unavailable."
    end
    return manager
end

local function GetNorthernSky()
    return _G.NorthernSkyRaidTools
end

addon.Integrations = {
    {
        id = "blizzard",
        name = "Blizzard Edit Mode",
        addonNames = { "Blizzard_EditMode" },
        reopenPanelAfterOpen = true,
        getMode = function()
            local manager = _G.EditModeManagerFrame
            if type(manager) == "table" and type(manager.IsEditModeActive) == "function" then
                return manager:IsEditModeActive()
            end
            if not C_AddOns.IsAddOnLoaded("Blizzard_EditMode") then
                return false
            end
        end,
        setMode = function(enabled)
            local manager, issue = GetBlizzardEditModeManager()
            if not manager then
                return false, issue
            end

            if enabled then
                if not manager:IsEditModeActive() then
                    if type(manager.CanEnterEditMode) == "function" and not manager:CanEnterEditMode() then
                        return false, "Blizzard Edit Mode cannot be entered right now."
                    end
                    ShowUIPanel(manager)
                end
            elseif manager:IsEditModeActive() then
                if type(manager.onCloseCallback) ~= "function" then
                    return false, "Blizzard Edit Mode close handler is unavailable."
                end
                manager.onCloseCallback()
            end
            return true
        end,
    },
    {
        id = "ellesmere",
        name = "EllesmereUI",
        addonNames = { "EllesmereUI" },
        getMode = function()
            local ui = _G.EllesmereUI
            if type(ui) == "table" and type(ui.IsUnlockModeActive) == "function" then
                return ui:IsUnlockModeActive()
            end
        end,
        setMode = function(enabled)
            local ui = _G.EllesmereUI
            if type(ui) ~= "table" or type(ui.ToggleUnlockMode) ~= "function" then
                return false, "EllesmereUI unlock-mode API is unavailable."
            end

            local active = ui:IsUnlockModeActive()
            if active ~= enabled then
                ui:ToggleUnlockMode()
            end
            return true
        end,
    },
    {
        id = "exwind",
        name = "ExwindTools",
        addonNames = { "ExwindCore", "ExwindTools" },
        getIssue = GetExwindIssue,
        getMode = GetExwindMode,
        setMode = function(enabled)
            local issue = GetExwindIssue()
            if issue then
                return false, issue
            end
            if GetExwindMode() ~= enabled then
                GetExwindUI():ToggleEditMode(enabled)
            end
            return true
        end,
    },
    {
        id = "kira",
        name = "KiraUI-Plugin",
        addonNames = { "KiraUI-Plugin" },
        getMode = function()
            local plugin = _G.KiraUIPlugin
            local api = type(plugin) == "table" and plugin.__ns
            if type(api) == "table" and type(api.EditModeActive) == "function" then
                return api.EditModeActive()
            end
            if type(api) == "table" and not C_AddOns.IsAddOnLoaded("KiraUI-Plugin_Options") then
                return false
            end
        end,
        setMode = function(enabled)
            if kiraTogglePending then
                return true, "pending"
            end

            local plugin = _G.KiraUIPlugin
            local api = type(plugin) == "table" and plugin.__ns
            if type(api) ~= "table" or type(api.ToggleEditMode) ~= "function" then
                return false, "KiraUI-Plugin edit-mode API is unavailable."
            end

            local active
            if type(api.EditModeActive) == "function" then
                active = api.EditModeActive()
            elseif not C_AddOns.IsAddOnLoaded("KiraUI-Plugin_Options") then
                active = false
            else
                return false, "KiraUI-Plugin edit-mode state is not available yet."
            end
            if active ~= enabled then
                kiraTogglePending = true
                api.ToggleEditMode()
                C_Timer.After(0.5, function()
                    kiraTogglePending = false
                end)
                return true, "pending"
            end
            return true
        end,
    },
    {
        id = "northern-sky",
        name = "Northern Sky Raid Tools",
        addonNames = { "NorthernSkyRaidTools" },
        activeStatus = "Reminder preview active - anchors unlocked",
        inactiveStatus = "Reminder preview closed",
        getMode = function()
            local nsrt = GetNorthernSky()
            if type(nsrt) == "table" then
                return nsrt.IsInPreview == true
            end
        end,
        setMode = function(enabled)
            local nsrt = GetNorthernSky()
            if type(nsrt) ~= "table" or type(nsrt.LoadUI) ~= "function" then
                return false, "Northern Sky Raid Tools API is unavailable."
            end

            -- IsInPreview is nil until the preview is first used.
            if (nsrt.IsInPreview == true) == enabled then
                return true
            end
            if not nsrt:LoadUI() then
                return false, "Northern Sky Raid Tools UI is still loading or unavailable."
            end
            if type(nsrt.TogglePreviewMode) ~= "function" then
                return false, "Northern Sky Raid Tools preview-mode API is unavailable."
            end

            nsrt:TogglePreviewMode()
            return true
        end,
    },
}
