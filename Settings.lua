-- The settings. With LimoUI they are a page in its window, without it a small
-- window of their own.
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

local MINIMAP_NAME = "Show a minimap button"
local MINIMAP_TOOLTIP = "A button at the edge of the minimap that opens LayoutWarden. Drag it to move it."
local MATCH_NAME = "Match EllesmereUI"
local NEWS_NAME, NEWS_BUTTON = "What's new", "Release notes"
local function ShowNews()
    addon.ToggleNews()
end
local canMatch = addon.CanMatchEllesmere()

-- LimoUI reads this when it opens the page. It needs nothing from LimoUI itself.
LimoUIPages = LimoUIPages or {}
LimoUIPages.LayoutWarden = {
    open = function()
        addon.TogglePanel()
    end,
    groups = {
        { title = "Options", options = {
            {
                type = "switch", name = MINIMAP_NAME, tooltip = MINIMAP_TOOLTIP,
                get = function()
                    return addon.db.minimap.shown
                end,
                set = SetMinimapButtonShown,
            },
            {
                type = "switch", name = MATCH_NAME,
                tooltip = canMatch and "Turn this off to give LayoutWarden the game's standard look. Needs a reload."
                    or "EllesmereUI is not installed, so LayoutWarden has the game's standard look.",
                reload = canMatch, -- LimoUI then offers the reload
                get = IsMatching,
                set = function(on)
                    addon.db.matchEllesmere = on
                end,
            },
            { type = "button", name = NEWS_NAME, text = NEWS_BUTTON, onClick = ShowNews },
        } },
    },
}

-- One setting per row: the name at the left, its control at the right
local function AddRow(index, name)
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
    return row
end

local function AddSwitchRow(index, name, explanation, isOn, setOn)
    local row = AddRow(index, name)
    addon.AddTooltip(row, name, explanation)

    local switch = addon.CreateSwitch(row, isOn, setOn)
    switch:SetPoint("RIGHT", -10, 0)
    return switch
end

local function CreateSettings()
    local rows = canMatch and 3 or 2
    window = addon.CreateWindow("LayoutWardenSettings", "LayoutWarden settings", 340,
        TOP + rows * (ROW_HEIGHT + GAP) - GAP + 13)

    window.minimapSwitch = AddSwitchRow(1, MINIMAP_NAME, MINIMAP_TOOLTIP,
        function() return addon.db.minimap.shown end, SetMinimapButtonShown)
    if canMatch then
        window.matchSwitch = AddSwitchRow(2, MATCH_NAME,
            "LayoutWarden's windows look like EllesmereUI. Turn this off for the game's own look. A change needs a reload.",
            IsMatching, SetMatching)
    end
    local row = AddRow(rows, NEWS_NAME)
    window.newsButton = addon.CreateButton(row, NEWS_BUTTON, ShowNews)
    window.newsButton:SetSize(110, 22)
    window.newsButton:SetPoint("RIGHT", -6, 0)
    addon.settingsWindow = window
end

function addon.ToggleSettings()
    if LimoUI_TogglePage then
        LimoUI_TogglePage("LayoutWarden")
        return
    end
    if not window then
        CreateSettings()
    end
    window:SetShown(not window:IsShown())
    if window:IsShown() then
        window:Raise()
    end
end

-- The panel is drawn above the LimoUI window, so it has to make way.
function addon.OpenSettingsFromPanel()
    addon.ToggleSettings()
    if LimoUI_TogglePage then
        -- That closed the window if it already showed this page.
        if LimoUIWindow and not LimoUIWindow:IsShown() then
            addon.ToggleSettings()
        end
        addon.panel:Hide()
    end
end
