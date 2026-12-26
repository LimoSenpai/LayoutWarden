-- The settings, in a small window of their own.
local _, addon = ...

local TOP = 39 -- Below the title
local ROW_HEIGHT, GAP = 30, 8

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

local function SetMinimapButtonShown(on)
    addon.db.minimap.shown = on
    addon.UpdateMinimapButton()
end

-- One setting per row: the name at the left, a switch at the right
local function AddSwitchRow(index, name, explanation, isOn, setOn)
    local top = -TOP - (index - 1) * (ROW_HEIGHT + GAP)
    local row = CreateFrame("Frame", nil, window)
    row:SetPoint("TOPLEFT", 14, top)
    row:SetPoint("TOPRIGHT", -14, top)
    row:SetHeight(ROW_HEIGHT)
    row:EnableMouse(true)
    addon.AddBox(row, 0.28)

    local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", 10, 0)
    label:SetText(name)
    addon.AddTooltip(row, name, explanation)

    local switch = addon.CreateSwitch(row, isOn, setOn)
    switch:SetPoint("RIGHT", -10, 0)
    return switch
end

local function CreateSettings()
    local canMatch = addon.CanMatchEllesmere()
    local rows = canMatch and 2 or 1
    window = addon.CreateWindow("LayoutWardenSettings", "LayoutWarden settings", 340,
        TOP + rows * (ROW_HEIGHT + GAP) - GAP + 13)

    window.minimapSwitch = AddSwitchRow(1, "Show a minimap button",
        "A button at the edge of the minimap that opens LayoutWarden. Drag it to move it.",
        function() return addon.db.minimap.shown end, SetMinimapButtonShown)
    if canMatch then
        window.matchSwitch = AddSwitchRow(2, "Match EllesmereUI",
            "LayoutWarden's windows look like EllesmereUI. Turn this off for the game's own look. A change needs a reload.",
            IsMatching, SetMatching)
    end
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
