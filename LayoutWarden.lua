local _, addon = ...

local COLORS = {
    background = { 0.035, 0.04, 0.04, 0.97 },
    border = { 0.22, 0.27, 0.25, 1 },
    accent = { 0.05, 0.82, 0.61, 1 },
    accentDark = { 0.035, 0.20, 0.16, 1 },
    row = { 0.075, 0.085, 0.08, 0.82 },
    rowBorder = { 0.14, 0.17, 0.15, 0.85 },
    text = { 0.92, 0.93, 0.92 },
    muted = { 0.62, 0.67, 0.64 },
    button = { 0.09, 0.11, 0.10, 1 },
    buttonHover = { 0.14, 0.18, 0.16, 1 },
}

local function SetBackdropColor(frame, key, borderKey)
    local color = COLORS[key]
    frame:SetBackdropColor(color[1], color[2], color[3], color[4])

    color = COLORS[borderKey or "border"]
    frame:SetBackdropBorderColor(color[1], color[2], color[3], color[4])
end

local function CreateActionButton(parent, text, width, primary)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, 28)
    button:SetBackdrop({
        bgFile = "Interface/Buttons/WHITE8x8",
        edgeFile = "Interface/Buttons/WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.label = label

    local function ApplyButtonStyle(hovered)
        if primary then
            local color = hovered and COLORS.accent or COLORS.accentDark
            button:SetBackdropColor(color[1], color[2], color[3], 1)
            button:SetBackdropBorderColor(
                COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 0.95
            )
            label:SetTextColor(1, 1, 1)
        else
            local color = hovered and COLORS.buttonHover or COLORS.button
            button:SetBackdropColor(color[1], color[2], color[3], color[4])
            button:SetBackdropBorderColor(
                COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4]
            )
            label:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3])
        end
    end

    button:SetScript("OnEnter", function()
        ApplyButtonStyle(true)
    end)
    button:SetScript("OnLeave", function()
        ApplyButtonStyle(false)
    end)
    ApplyButtonStyle(false)
    return button
end

local function CreateStyledCheckbox(parent)
    local checkbox = CreateFrame("CheckButton", nil, parent, "BackdropTemplate")
    checkbox:SetSize(24, 24)
    checkbox:SetBackdrop({
        bgFile = "Interface/Buttons/WHITE8x8",
        edgeFile = "Interface/Buttons/WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    checkbox:SetBackdropColor(
        COLORS.button[1], COLORS.button[2], COLORS.button[3], COLORS.button[4]
    )
    checkbox:SetBackdropBorderColor(
        COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4]
    )

    local check = checkbox:CreateTexture(nil, "OVERLAY")
    check:SetTexture("Interface/Buttons/UI-CheckBox-Check")
    check:SetSize(20, 20)
    check:SetPoint("CENTER")
    check:SetVertexColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3])
    checkbox.checkMark = check

    checkbox.UpdateStyle = function(self)
        if self:GetChecked() then
            check:Show()
            self:SetBackdropBorderColor(
                COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 0.9
            )
        else
            check:Hide()
            self:SetBackdropBorderColor(
                COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4]
            )
        end
    end
    checkbox:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(
            COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 0.9
        )
    end)
    checkbox:SetScript("OnLeave", function(self)
        self:UpdateStyle()
    end)
    checkbox:SetScript("OnClick", function(self)
        self:UpdateStyle()
    end)
    checkbox:UpdateStyle()
    return checkbox
end

local function CreateCloseButton(parent)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(24, 24)
    button:SetPoint("TOPRIGHT", -10, -10)
    button:SetBackdrop({
        bgFile = "Interface/Buttons/WHITE8x8",
        edgeFile = "Interface/Buttons/WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button:SetBackdropColor(
        COLORS.button[1], COLORS.button[2], COLORS.button[3], COLORS.button[4]
    )
    button:SetBackdropBorderColor(
        COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4]
    )

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    label:SetPoint("CENTER", 0, 1)
    label:SetText("x")
    label:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3])

    button:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.16, 0.07, 0.07, 1)
        self:SetBackdropBorderColor(0.75, 0.25, 0.22, 1)
        label:SetTextColor(1, 0.48, 0.42)
    end)
    button:SetScript("OnLeave", function(self)
        self:SetBackdropColor(
            COLORS.button[1], COLORS.button[2], COLORS.button[3], COLORS.button[4]
        )
        self:SetBackdropBorderColor(
            COLORS.border[1], COLORS.border[2], COLORS.border[3], COLORS.border[4]
        )
        label:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3])
    end)
    button:SetScript("OnClick", function()
        parent:Hide()
    end)
    return button
end

local function IsAddonInstalled(addonNames)
    for _, name in ipairs(addonNames) do
        if C_AddOns.DoesAddOnExist(name) then
            return true
        end
    end
    return false
end

local function InitializeDatabase()
    EditModeHubDB = type(EditModeHubDB) == "table" and EditModeHubDB or {}
    EditModeHubDB.selected = type(EditModeHubDB.selected) == "table" and EditModeHubDB.selected or {}
    addon.db = EditModeHubDB
end

local function CreatePanel()
    local panel = CreateFrame("Frame", "LayoutWardenPanel", UIParent, "BackdropTemplate")
    panel:SetSize(440, 410)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel:SetBackdrop({
        bgFile = "Interface/Buttons/WHITE8x8",
        edgeFile = "Interface/Buttons/WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    SetBackdropColor(panel, "background")

    local accentLine = panel:CreateTexture(nil, "ARTWORK")
    accentLine:SetTexture("Interface/Buttons/WHITE8x8")
    accentLine:SetPoint("TOPLEFT", 1, -1)
    accentLine:SetPoint("TOPRIGHT", -1, -1)
    accentLine:SetHeight(2)
    accentLine:SetVertexColor(
        COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 0.95
    )

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, -18)
    title:SetText("LayoutWarden")
    title:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3])

    CreateCloseButton(panel)

    local intro = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
    intro:SetWidth(395)
    intro:SetJustifyH("LEFT")
    intro:SetText("Select the addons you use, then open or close their edit modes together.")
    intro:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3])

    panel.rows = {}
    for index, integration in ipairs(addon.Integrations) do
        local row = CreateFrame("Frame", nil, panel, "BackdropTemplate")
        row:SetSize(400, 46)
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -76 - ((index - 1) * 50))
        row:SetBackdrop({
            bgFile = "Interface/Buttons/WHITE8x8",
            edgeFile = "Interface/Buttons/WHITE8x8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        SetBackdropColor(row, "row", "rowBorder")

        row.checkbox = CreateStyledCheckbox(row)
        row.checkbox:SetPoint("LEFT", 0, 0)
        row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.label:SetPoint("LEFT", row.checkbox, "RIGHT", 4, 5)
        row.label:SetText(integration.name)
        row.label:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3])

        row.status = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.status:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -2)
        row.status:SetJustifyH("LEFT")
        row.status:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3])

        row.checkbox:SetScript("OnClick", function(button)
            addon.db.selected[integration.id] = button:GetChecked() and true or false
            button:UpdateStyle()
            panel:RefreshRows()
        end)
        panel.rows[index] = { frame = row, integration = integration }
    end

    local statusMessage = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusMessage:SetPoint("BOTTOMLEFT", 20, 57)
    statusMessage:SetWidth(395)
    statusMessage:SetJustifyH("LEFT")
    statusMessage:SetText("")
    panel.statusMessage = statusMessage

    local openButton = CreateActionButton(panel, "Open Selected", 150, true)
    openButton:SetPoint("BOTTOMLEFT", 20, 20)

    local closeButton = CreateActionButton(panel, "Close Selected", 150, false)
    closeButton:SetPoint("LEFT", openButton, "RIGHT", 10, 0)

    local refreshButton = CreateActionButton(panel, "Refresh", 80, false)
    refreshButton:SetPoint("LEFT", closeButton, "RIGHT", 10, 0)

    panel.RefreshRows = function()
        for _, rowData in ipairs(panel.rows) do
            local integration = rowData.integration
            local row = rowData.frame
            row.checkbox:SetChecked(addon.db.selected[integration.id] == true)
            row.checkbox:UpdateStyle()

            local installed = IsAddonInstalled(integration.addonNames)
            local active = integration.getMode()
            local status
            if not installed then
                status = "|cffff6666Not detected|r"
            elseif integration.getIssue then
                local issue = integration.getIssue()
                if issue then
                    status = "|cffffff66" .. issue .. "|r"
                elseif active == true then
                    status = "|cff66ff66Installed - "
                        .. (integration.activeStatus or "edit mode active") .. "|r"
                elseif active == false then
                    status = "|cffaaaaaaInstalled - "
                        .. (integration.inactiveStatus or "edit mode closed") .. "|r"
                else
                    status = "|cffffff66Installed - edit mode status unavailable|r"
                end
            elseif active == true then
                status = "|cff66ff66Installed - "
                    .. (integration.activeStatus or "edit mode active") .. "|r"
            elseif active == false then
                status = "|cffaaaaaaInstalled - "
                    .. (integration.inactiveStatus or "edit mode closed") .. "|r"
            else
                status = "|cffffff66Installed - edit mode status unavailable|r"
            end
            row.status:SetText(status)
            row.checkbox:SetEnabled(installed)
            row.label:SetAlpha(installed and 1 or 0.55)
            row.status:SetAlpha(installed and 1 or 0.75)
        end
    end

    local function ApplySelected(enabled)
        if InCombatLockdown() then
            panel.statusMessage:SetText("|cffff6666Edit modes cannot be changed during combat.|r")
            return
        end

        local messages = {}
        local requestedKira = false
        local reopenPanel = false
        for _, integration in ipairs(addon.Integrations) do
            if addon.db.selected[integration.id] then
                if not IsAddonInstalled(integration.addonNames) then
                    messages[#messages + 1] = integration.name .. " is not installed."
                else
                    local ok, pendingOrError = integration.setMode(enabled)
                    if not ok then
                        messages[#messages + 1] = pendingOrError
                    elseif integration.id == "kira" and pendingOrError == "pending" then
                        requestedKira = true
                    end
                    if ok and enabled and integration.reopenPanelAfterOpen then
                        reopenPanel = true
                    end
                end
            end
        end

        if reopenPanel then
            C_Timer.After(0.15, function()
                if not panel:IsShown() then
                    panel:Show()
                end
                local manager = _G.EditModeManagerFrame
                if manager and manager.GetFrameLevel then
                    panel:SetFrameStrata(manager:GetFrameStrata())
                    panel:SetFrameLevel(manager:GetFrameLevel() + 10)
                end
                panel:Raise()
                panel:RefreshRows()
            end)
        end

        if requestedKira then
            local message = enabled
                and "KiraUI-Plugin edit mode was requested."
                or "KiraUI-Plugin may ask you to confirm when closing with unsaved changes."
            panel.statusMessage:SetText(message)
            C_Timer.After(0.5, function()
                panel:RefreshRows()
                if panel:IsShown() and not enabled then
                    panel.statusMessage:SetText(message)
                end
            end)
        end
        if #messages > 0 then
            panel.statusMessage:SetText("|cffff6666" .. table.concat(messages, " ") .. "|r")
        elseif not requestedKira then
            panel.statusMessage:SetText("")
        end
        panel:RefreshRows()
    end

    openButton:SetScript("OnClick", function()
        ApplySelected(true)
    end)
    closeButton:SetScript("OnClick", function()
        ApplySelected(false)
    end)
    refreshButton:SetScript("OnClick", function()
        panel.statusMessage:SetText("")
        panel:RefreshRows()
    end)

    panel:Hide()
    panel:RefreshRows()
    return panel
end

local function TogglePanel()
    if not addon.panel then
        addon.panel = CreatePanel()
    end

    if addon.panel:IsShown() then
        addon.panel:Hide()
    else
        addon.panel:RefreshRows()
        addon.panel:Show()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function()
    InitializeDatabase()
    addon.panel = CreatePanel()
    table.insert(UISpecialFrames, "LayoutWardenPanel")

    SLASH_LAYOUTWARDEN1 = "/layoutwarden"
    SLASH_LAYOUTWARDEN2 = "/editmodehub"
    SLASH_LAYOUTWARDEN3 = "/emhub"
    SlashCmdList.LAYOUTWARDEN = TogglePanel
    print("|cff66ccffLayoutWarden|r loaded. Type /layoutwarden to open the addon list.")
end)
