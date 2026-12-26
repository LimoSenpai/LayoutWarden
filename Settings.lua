-- The settings, in a small window of their own.
local _, addon = ...

local window -- Made when it is first opened

local function IsMatching()
    return addon.db.matchEllesmere ~= false
end

-- EUI can't take its look off again, so a change needs a reload.
local function SetMatching(on)
    addon.db.matchEllesmere = on
    if on ~= addon.matchedAtLogin then
        StaticPopup_Show("LAYOUTWARDEN_RELOAD_LOOK")
    else
        StaticPopup_Hide("LAYOUTWARDEN_RELOAD_LOOK")
    end
end

local function CreateSettings()
    window = addon.CreateWindow("LayoutWardenSettings", "LayoutWarden settings", 340, 82)

    local row = CreateFrame("Frame", nil, window)
    row:SetPoint("TOPLEFT", 14, -39)
    row:SetPoint("TOPRIGHT", -14, -39)
    row:SetHeight(30)
    row:EnableMouse(true)
    addon.AddBox(row, 0.28)

    local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", 10, 0)
    label:SetText("Match EllesmereUI")
    addon.AddTooltip(row, "Match EllesmereUI",
        "LayoutWarden's windows look like EllesmereUI. Turn this off for the game's own look. A change needs a reload.")

    row.switch = addon.CreateSwitch(row, IsMatching, SetMatching)
    row.switch:SetPoint("RIGHT", -10, 0)
    window.switch = row.switch
    addon.settingsWindow = window
end

function addon.ToggleSettings()
    if not window then
        CreateSettings()
    end
    window:SetShown(not window:IsShown())
    if window:IsShown() then
        window:Raise()
    end
end
