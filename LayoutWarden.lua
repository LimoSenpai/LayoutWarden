local ADDON, addon = ...

local MARGIN, TOP = 14, 37 -- To the edges of the window, and below its title
local GAP = 8 -- Between the cards
local COLUMNS = 2
local CARD_WIDTH, CARD_HEIGHT = 212, 54
local CHECKBOX_ROOM = 44 -- What a card needs besides the name
local BUTTON_HEIGHT = 22
local REFRESH_SECONDS = 0.5

local GRAY = { 0.65, 0.65, 0.65 }
local DIM = { 0.5, 0.5, 0.5 }
local WARNING = { 1, 0.76, 0.28 }
local ERROR = { 1, 0.4, 0.4 }

local function IsAddonInstalled(addonNames)
    for _, name in ipairs(addonNames) do
        if C_AddOns.DoesAddOnExist(name) then
            return true
        end
    end
    return false
end

-- An addon that is switched off in the AddOns list is installed, but can't be used.
local function IsAddonEnabled(addonNames)
    local character = UnitName("player")
    for _, name in ipairs(addonNames) do
        if C_AddOns.DoesAddOnExist(name)
            and (C_AddOns.IsAddOnLoaded(name) or C_AddOns.GetAddOnEnableState(name, character) > 0) then
            return true
        end
    end
    return false
end

local function InitializeDatabase()
    local isNewUser = type(EditModeHubDB) ~= "table"
    EditModeHubDB = type(EditModeHubDB) == "table" and EditModeHubDB or {}
    EditModeHubDB.selected = type(EditModeHubDB.selected) == "table" and EditModeHubDB.selected or {}
    -- The angle is in degrees, counterclockwise from the right. CraftWright starts at 200, BiSmith at 230.
    EditModeHubDB.minimap = type(EditModeHubDB.minimap) == "table" and EditModeHubDB.minimap or { shown = true, angle = 260 }
    addon.db = EditModeHubDB
    if isNewUser then
        addon.SkipNews()
    end
end

-------------------------------------------------------------------------------
-- A card: one addon. Click it to select it.
-------------------------------------------------------------------------------

-- Returns the text, its color (nil for the accent) and an explanation for the tooltip.
local function GetStatus(card)
    local integration = card.integration
    if not card.usable then
        return "Disabled", DIM, "Turned off in the game's AddOns list."
    end
    local issue = integration.getIssue and integration.getIssue()
    if issue then
        return "Not available", WARNING, issue
    end
    local active = integration.getMode()
    if active == nil then
        return "Status unknown", WARNING, "LayoutWarden can't tell whether this edit mode is open."
    end
    return active and "Open" or "Closed", not active and GRAY or nil, integration.note
end

local function RefreshCard(card)
    local r, g, b = addon.GetAccent()
    local selected = card.usable and addon.db.selected[card.integration.id] == true

    card.selected = selected
    card.check:SetShown(selected)
    card.check:SetVertexColor(r, g, b)
    if selected then
        card:SetBorderColor(r, g, b, 1)
    else
        card:SetBorderColor(1, 1, 1, 0.12)
    end

    local text, color, explanation = GetStatus(card)
    card.status:SetText(text)
    if color then
        card.status:SetTextColor(color[1], color[2], color[3])
    else
        card.status:SetTextColor(r, g, b)
    end
    card.explanation = explanation
end

local function CreateCard(parent, integration)
    local card = CreateFrame("Button", nil, parent)
    card.integration = integration
    card.usable = IsAddonEnabled(integration.addonNames)
    addon.AddBox(card, 0.28)

    card.name = card:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    card.name:SetPoint("TOPLEFT", 10, -10)
    card.name:SetText(integration.name)

    card.status = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    card.status:SetPoint("BOTTOMLEFT", 10, 10)

    local box = CreateFrame("Frame", nil, card)
    box:SetSize(14, 14)
    box:SetPoint("TOPRIGHT", -10, -9)
    box:SetShown(card.usable)
    addon.AddBox(box, 0.7)
    card.check = box:CreateTexture(nil, "OVERLAY")
    card.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    card.check:SetDesaturated(true) -- Loses its gold, to take the accent color
    card.check:SetSize(18, 18)
    card.check:SetPoint("CENTER")

    if card.usable then
        local hover = card:CreateTexture(nil, "HIGHLIGHT")
        hover:SetColorTexture(1, 1, 1, 0.08)
        hover:SetAllPoints()
        card:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            addon.db.selected[integration.id] = not addon.db.selected[integration.id]
            RefreshCard(card)
        end)
    else
        card.name:SetTextColor(DIM[1], DIM[2], DIM[3])
    end
    addon.AddTooltip(card, integration.name, function()
        return card.explanation
    end)
    return card
end

-------------------------------------------------------------------------------
-- The addons you don't have, in a small window of their own
-------------------------------------------------------------------------------

local MORE_WIDTH, MORE_ROW = 240, 24

local function CreateMoreWindow(panel, names)
    local window = addon.CreateWindow("LayoutWardenMoreAddons", "More addons",
        MORE_WIDTH, 61 + #names * (MORE_ROW + 4) + 8)
    window:ClearAllPoints()
    window:SetPoint("CENTER", panel)

    local intro = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", MARGIN, -37)
    intro:SetText("Also works with these, if installed:")

    window.rows = {}
    for i, name in ipairs(names) do
        local row = CreateFrame("Frame", nil, window)
        row:SetPoint("TOPLEFT", MARGIN, -61 - (i - 1) * (MORE_ROW + 4))
        row:SetSize(MORE_WIDTH - 2 * MARGIN, MORE_ROW)
        addon.AddBox(row, 0.28)
        row.name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        row.name:SetPoint("LEFT", 10, 0)
        row.name:SetText(name)
        window.rows[i] = row
    end
    return window
end

-------------------------------------------------------------------------------
-- The window
-------------------------------------------------------------------------------

-- The height follows the number of addons, and the message when there is one.
local function UpdateHeight(panel)
    local rows = math.ceil(#panel.cards / COLUMNS)
    local height = TOP + rows * (CARD_HEIGHT + GAP) + 4 + BUTTON_HEIGHT + MARGIN
    if panel.moreButton then
        height = height + BUTTON_HEIGHT + GAP
    end
    if panel.message:IsShown() then
        height = height + panel.message:GetStringHeight() + 10
    end
    panel:SetHeight(height)
end

local function SetMessage(panel, text, color)
    panel.message:SetShown(text ~= nil)
    panel.message:SetText(text or "")
    color = color or GRAY
    panel.message:SetTextColor(color[1], color[2], color[3])
    UpdateHeight(panel)
end

local function ApplySelected(panel, enabled)
    if InCombatLockdown() then
        SetMessage(panel, "Edit modes cannot be changed during combat.", ERROR)
        return
    end

    local errors = {}
    local count = 0
    local requestedKira = false
    local reopenPanel = false
    for _, card in ipairs(panel.cards) do
        local integration = card.integration
        if card.usable and addon.db.selected[integration.id] then
            count = count + 1
            -- An error in one addon must not keep the others from opening or closing.
            -- It still goes to the game's error handler.
            local ran, ok, pendingOrError = xpcall(integration.setMode, CallErrorHandler, enabled)
            if not ran then
                ok, pendingOrError = false,
                    integration.name .. " could not be " .. (enabled and "opened." or "closed.")
            end
            if not ok then
                errors[#errors + 1] = pendingOrError
            elseif integration.id == "kira" and pendingOrError == "pending" then
                requestedKira = true
            end
            -- After an error the panel may already be gone, and it has to show the message.
            if (ok or not ran) and enabled and integration.reopenPanelAfterOpen then
                reopenPanel = true
            end
        end
    end

    if reopenPanel then
        C_Timer.After(0.15, function()
            panel:Show()
            panel:Raise()
            panel:Refresh()
        end)
    end

    if #errors > 0 then
        SetMessage(panel, table.concat(errors, " "), ERROR)
    elseif count == 0 then
        SetMessage(panel, "Click the addons you want first.")
    elseif requestedKira and not enabled then
        SetMessage(panel, "KiraUI-Plugin may ask you to confirm when closing with unsaved changes.")
    else
        SetMessage(panel, nil)
    end
    panel:Refresh()
end

local function CreatePanel()
    local panel = addon.CreateWindow("LayoutWardenPanel", "LayoutWarden",
        COLUMNS * (CARD_WIDTH + GAP) - GAP + 2 * MARGIN, 260)

    -- Addons you don't have get no card. What you can use comes first.
    panel.cards = {}
    local unusable, missing = {}, {}
    for _, integration in ipairs(addon.Integrations) do
        if IsAddonInstalled(integration.addonNames) then
            local card = CreateCard(panel, integration)
            table.insert(card.usable and panel.cards or unusable, card)
        else
            table.insert(missing, integration.name)
        end
    end
    for _, card in ipairs(unusable) do
        table.insert(panel.cards, card)
    end

    -- Names are never cut off, so a long one makes all cards wider.
    local width = CARD_WIDTH
    for _, card in ipairs(panel.cards) do
        width = math.max(width, math.ceil(card.name:GetStringWidth()) + CHECKBOX_ROOM)
    end
    local inner = COLUMNS * (width + GAP) - GAP
    panel:SetWidth(inner + 2 * MARGIN)
    for i, card in ipairs(panel.cards) do
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        card:SetSize(width, CARD_HEIGHT)
        card:SetPoint("TOPLEFT", MARGIN + column * (width + GAP), -TOP - row * (CARD_HEIGHT + GAP))
    end

    local bottom = MARGIN -- Of the Open and Close buttons
    if #missing > 0 then
        panel.moreButton = addon.CreateButton(panel, "More addons", function()
            if not panel.moreWindow then
                panel.moreWindow = CreateMoreWindow(panel, missing)
                panel.moreWindow:Show()
            else
                panel.moreWindow:SetShown(not panel.moreWindow:IsShown())
            end
        end)
        panel.moreButton:SetPoint("BOTTOMLEFT", MARGIN, MARGIN)
        panel.moreButton:SetWidth(inner)
        bottom = MARGIN + BUTTON_HEIGHT + GAP
    end

    panel.openButton = addon.CreateButton(panel, "Open selected", function()
        ApplySelected(panel, true)
    end)
    panel.openButton:SetPoint("BOTTOMLEFT", MARGIN, bottom)
    panel.openButton:SetWidth(width)
    panel.closeButton = addon.CreateButton(panel, "Close selected", function()
        ApplySelected(panel, false)
    end)
    panel.closeButton:SetPoint("BOTTOMRIGHT", -MARGIN, bottom)
    panel.closeButton:SetWidth(width)

    panel.message = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    panel.message:SetPoint("BOTTOMLEFT", panel.openButton, "TOPLEFT", 0, 10)
    panel.message:SetWidth(inner)
    panel.message:SetJustifyH("LEFT")

    panel.settingsButton = addon.CreateButton(panel, "Settings", addon.OpenSettingsFromPanel)
    panel.settingsButton:SetSize(80, 22)
    panel.settingsButton:SetPoint("TOPRIGHT", -32, 0)
    panel.settingsButton:SetFrameLevel(510) -- Above the title bar

    function panel:Refresh()
        for _, card in ipairs(self.cards) do
            RefreshCard(card)
        end
    end

    -- Edit modes can also be opened and closed elsewhere, so keep looking.
    panel:SetScript("OnShow", function(self)
        self:Refresh()
        self.ticker = C_Timer.NewTicker(REFRESH_SECONDS, function()
            self:Refresh()
        end)
    end)
    panel:SetScript("OnHide", function(self)
        self.ticker:Cancel()
        if self.moreWindow then
            self.moreWindow:Hide()
        end
    end)

    SetMessage(panel, nil)
    addon.WithAccent(function()
        panel:Refresh()
    end)
    return panel
end

function addon.TogglePanel()
    SetMessage(addon.panel, nil) -- An old message no longer applies
    addon.panel:SetShown(not addon.panel:IsShown())
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name == ADDON then
            self:UnregisterEvent("ADDON_LOADED")
            InitializeDatabase()
            addon.CreateMinimapButton() -- Before other addons look for buttons at login
            addon.CreateBroker()
        end
        return
    end

    addon.InitializeSkin()
    addon.panel = CreatePanel()
    addon.AnnounceNews()

    SLASH_LAYOUTWARDEN1 = "/layoutwarden"
    SLASH_LAYOUTWARDEN2 = "/editmodehub"
    SLASH_LAYOUTWARDEN3 = "/emhub"
    SlashCmdList.LAYOUTWARDEN = addon.TogglePanel
    print("|cff66ccffLayoutWarden|r loaded. Type /layoutwarden to open the addon list.")
end)
