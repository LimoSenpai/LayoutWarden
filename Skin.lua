-- The look, the same as CraftWright's. With EllesmereUI (EUI), its public skinning API
-- (SKINNING_API.md) paints the windows. Without it, or with that look turned off, they
-- keep the game's standard look. The accent is EUI's, or else the color of your class.
local _, addon = ...

local MEDIA = "Interface\\AddOns\\LayoutWarden\\Media\\"
local GLOW_TOP, GLOW_CORNER = 0.12, 0.22 -- Opacity
local GLOW_SIZE = 200 -- How far the light reaches into the window
local TITLE_HEIGHT = 25 -- EUI's dark title strip, which we leave alone

local skin = nil -- EUI's functions, once it hands them to us
local parts = {} -- What EUI has to paint: { kind, frame }
local accentPainters = {}
local paint = {}

-------------------------------------------------------------------------------
-- Accent color
-------------------------------------------------------------------------------

function addon.GetAccent()
    if skin then
        return skin.GetAccentColor()
    end
    local _, class = UnitClass("player") -- A third value would be taken for a tint
    return C_ClassColor.GetClassColor(class):GetRGB()
end

-- Runs now, and again whenever the accent changes.
function addon.WithAccent(painter)
    table.insert(accentPainters, painter)
    painter(addon.GetAccent())
end

local function PaintAccents()
    for _, painter in ipairs(accentPainters) do
        painter(addon.GetAccent())
    end
end

-------------------------------------------------------------------------------
-- EllesmereUI's look
-------------------------------------------------------------------------------

-- Dark stone, lit in the accent color. EUI keeps clearing the art on frames it has
-- painted, so ours sits on a frame of its own, at the same level.
local function AddBackdrop(frame)
    local layer = CreateFrame("Frame", nil, frame)
    layer:SetFrameLevel(frame:GetFrameLevel())
    layer:SetAllPoints(frame)

    local stone = layer:CreateTexture(nil, "BACKGROUND", nil, -5)
    stone:SetTexture(MEDIA .. "stone.png", "REPEAT", "REPEAT")
    stone:SetHorizTile(true)
    stone:SetVertTile(true)
    stone:SetPoint("TOPLEFT", 2, -TITLE_HEIGHT)
    stone:SetPoint("BOTTOMRIGHT", -2, 2)

    local top = layer:CreateTexture(nil, "BACKGROUND", nil, -4)
    top:SetColorTexture(1, 1, 1, 1)
    top:SetPoint("TOPLEFT", stone)
    top:SetPoint("TOPRIGHT", stone)
    top:SetHeight(GLOW_SIZE / 3)

    local corners = {}
    for i, point in ipairs({ "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        local corner = layer:CreateTexture(nil, "BACKGROUND", nil, -4)
        corner:SetTexture(MEDIA .. "corner-glow.png")
        corner:SetPoint(point, stone)
        -- Small windows are lower than the light is high.
        local size = math.min(GLOW_SIZE, frame:GetHeight() - TITLE_HEIGHT - 2)
        corner:SetSize(size, size)
        if i == 2 then
            corner:SetTexCoord(1, 0, 0, 1) -- Mirrored
        end
        corners[i] = corner
    end

    local line = layer:CreateTexture(nil, "BACKGROUND", nil, -3)
    line:SetPoint("TOPLEFT", stone)
    line:SetPoint("TOPRIGHT", stone)
    PixelUtil.SetHeight(line, 1, 1)

    addon.WithAccent(function(r, g, b)
        top:SetGradient("VERTICAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, GLOW_TOP))
        corners[1]:SetVertexColor(r, g, b, GLOW_CORNER)
        corners[2]:SetVertexColor(r, g, b, GLOW_CORNER)
        line:SetColorTexture(r, g, b, 0.4)
    end)
end

function paint.window(frame)
    skin.Shell(frame)
    AddBackdrop(frame)
    if frame.NineSlice then
        skin.FadeNineSlice(frame.NineSlice)
    end
    if frame.Bg then
        frame.Bg:SetAlpha(0)
    end
    skin.White(frame.TitleContainer.TitleText)
    skin.CloseButton(frame.ClosePanelButton)
end

function paint.button(button)
    skin.Button(button)
    skin.StateButtonLabel(button)
end

-- The "What's new" window that the LimoUI addons share. Whichever addon is first paints
-- it, so this look is the same as theirs.
local painted = setmetatable({}, { __mode = "k" })

local function Once(frame)
    if not frame or painted[frame] then
        return false
    end
    painted[frame] = true
    return true
end

local function NewLayer(parent)
    local layer = CreateFrame("Frame", nil, parent)
    layer:SetFrameLevel(parent:GetFrameLevel())
    layer:SetAllPoints(parent)
    return layer
end

local function PaintNewsStage(stage)
    stage.Background:SetAlpha(0)
    skin.FadeNineSlice(stage.NineSlice)
    local pane = NewLayer(stage)
    skin.Panel(pane, { noBg = true })
    local fill = NewLayer(pane):CreateTexture(nil, "BACKGROUND", nil, -3)
    fill:SetColorTexture(0, 0, 0, 0.28)
    fill:SetAllPoints()
    addon.WithAccent(function(r, g, b)
        stage.Title:SetTextColor(r, g, b)
    end)
end

-- Called each time the window is laid out. It keeps the standard look without EUI.
function addon.SkinNews(window)
    if not skin then
        return
    end
    if Once(window) then
        paint.window(window)
    end
    local stage = window.Stage
    if Once(stage) then
        PaintNewsStage(stage)
        for _, button in ipairs({ stage.Back, stage.Next, window.Older, window.Newer }) do
            paint.button(button)
        end
    end
    -- What is new stays yellow. The same header can be another group in the next release.
    for _, header in ipairs(window.headers) do
        if not header.isNew then
            header:SetTextColor(addon.GetAccent())
        end
    end
    for _, list in ipairs({ window.rows, window.addonRows }) do
        for _, row in ipairs(list) do
            if Once(row) then
                addon.WithAccent(function(r, g, b)
                    row.Selected:SetColorTexture(r, g, b, 0.15)
                end)
            end
        end
    end
end

local function Style(kind, frame)
    table.insert(parts, { kind = kind, frame = frame })
    if skin then
        paint[kind](frame)
    end
    return frame
end

-- Whether EUI is there to match. Its look can still be turned off in our settings.
function addon.CanMatchEllesmere()
    return EllesmereUI ~= nil and EllesmereUI.RegisterSkin ~= nil
end

function addon.InitializeSkin()
    if not addon.CanMatchEllesmere() then
        return
    end

    addon.matchedAtLogin = addon.db.matchEllesmere ~= false
    if addon.matchedAtLogin then
        EllesmereUI.RegisterSkin("LayoutWarden", function(functions)
            skin = functions
            for _, part in ipairs(parts) do
                -- One broken piece should not take the others down with it.
                xpcall(paint[part.kind], CallErrorHandler, part.frame)
            end
            PaintAccents()
            skin.OnLooksChanged(PaintAccents)
        end)
    end

    StaticPopupDialogs["LAYOUTWARDEN_RELOAD_LOOK"] = {
        text = "LayoutWarden changes its look after a reload of the interface.",
        button1 = "Reload now",
        button2 = "Later",
        OnAccept = function()
            ReloadUI()
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
end

-------------------------------------------------------------------------------
-- Building blocks
-------------------------------------------------------------------------------

function addon.CreateWindow(name, title, width, height)
    local window = CreateFrame("Frame", name, UIParent, "DefaultPanelFlatTemplate")
    window:Hide()
    window:SetSize(width, height)
    window:SetPoint("CENTER")
    window:SetTitle(title)
    window:SetFrameStrata("TOOLTIP") -- The highest, so edit modes don't cover it
    window:SetToplevel(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window.ClosePanelButton = CreateFrame("Button", nil, window, "UIPanelCloseButtonDefaultAnchors")
    table.insert(UISpecialFrames, name) -- Closes with Escape
    return Style("window", window)
end

function addon.CreateButton(parent, text, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetHeight(22)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return Style("button", button)
end

-- A see-through dark box with a thin border. SetBorderColor changes the border.
function addon.AddBox(frame, opacity)
    local fill = frame:CreateTexture(nil, "BACKGROUND")
    fill:SetColorTexture(0, 0, 0, opacity)
    fill:SetAllPoints()

    local edges = {}
    for i, points in ipairs({
        { "TOPLEFT", "TOPRIGHT" },
        { "BOTTOMLEFT", "BOTTOMRIGHT" },
        { "TOPLEFT", "BOTTOMLEFT" },
        { "TOPRIGHT", "BOTTOMRIGHT" },
    }) do
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetPoint(points[1])
        edge:SetPoint(points[2])
        if i <= 2 then
            PixelUtil.SetHeight(edge, 1, 1)
        else
            PixelUtil.SetWidth(edge, 1, 1)
        end
        edges[i] = edge
    end

    function frame:SetBorderColor(r, g, b, a)
        for _, edge in ipairs(edges) do
            edge:SetColorTexture(r, g, b, a)
        end
    end
    frame:SetBorderColor(1, 1, 1, 0.12)
end

function addon.AddTooltip(frame, title, text)
    frame:HookScript("OnEnter", function(self)
        local line = type(text) == "function" and text() or text
        if type(line) ~= "string" then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 1, 1)
        GameTooltip:AddLine(line, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", GameTooltip_Hide)
end

-- An on/off switch: gray, or in the accent color when it is on
function addon.CreateSwitch(parent, isOn, setOn)
    local switch = CreateFrame("Button", nil, parent)
    switch:SetSize(32, 16)
    local track = switch:CreateTexture(nil, "ARTWORK")
    track:SetTexture(MEDIA .. "switch-track.png")
    track:SetAllPoints()
    local knob = switch:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(MEDIA .. "switch-knob.png")
    knob:SetSize(12, 12)

    local function Paint()
        knob:ClearAllPoints()
        if isOn() then
            local r, g, b = addon.GetAccent()
            knob:SetPoint("RIGHT", -2, 0)
            track:SetVertexColor(r, g, b)
            -- A white knob gets lost on a very light color, such as Priest or Rogue
            local light = 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.85
            local shade = light and 0.15 or 1
            knob:SetVertexColor(shade, shade, shade)
        else
            knob:SetPoint("LEFT", 2, 0)
            track:SetVertexColor(0.35, 0.35, 0.35)
            knob:SetVertexColor(1, 1, 1)
        end
    end
    switch:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        setOn(not isOn())
        Paint()
    end)
    addon.WithAccent(Paint)
    return switch
end
