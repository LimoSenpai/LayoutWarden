"""A small simulated WoW client: enough of the API to load LayoutWarden and click around.

Based on tests/wow.py in the LimoUI workspace. Needs: pip install lupa
"""
from pathlib import Path

import lupa.lua51 as lupa

ROOT = Path(__file__).resolve().parent.parent

PRELUDE = r'''
frames, timers, tickers, combat, reloads = {}, {}, {}, false, 0
local methods, templates = {}, {}
-- Methods that only change how things look. Anything else that is missing is an error.
local COSMETIC = {}
for name in ([[SetFrameLevel SetToplevel SetClampedToScreen EnableMouse SetMovable
    RegisterForDrag StartMoving StopMovingOrSizing SetAllPoints SetTexCoord SetHorizTile SetVertTile
    SetGradient SetDesaturated SetWordWrap SetJustifyV SetJustifyH SetAlpha Raise SetHighlightTexture LockHighlight UnlockHighlight]]):gmatch("%S+") do COSMETIC[name] = true end

local function newObject(kind, parent)
    local o = { kind = kind, parent = parent, visible = true, scripts = {}, w = 0, h = 0, points = {} }
    return setmetatable(o, { __index = function(_, k)
        if methods[k] then return methods[k] end
        if COSMETIC[k] then return function() end end
    end })
end
function methods:SetScript(n, f) self.scripts[n] = f end
function methods:HookScript(n, f)
    local old = self.scripts[n]
    self.scripts[n] = function(...) if old then old(...) end f(...) end
end
function methods:Fire(n, ...) if self.scripts[n] then return self.scripts[n](self, ...) end end
function methods:Show() local was = self.visible; self.visible = true; if not was then self:Fire("OnShow") end end
function methods:Hide() local was = self.visible; self.visible = false; if was then self:Fire("OnHide") end end
function methods:SetShown(s) if s then self:Show() else self:Hide() end end
function methods:IsShown() return self.visible end
function methods:SetText(t) self.text = t end
function methods:SetTitle(t) self.title = t end
function methods:SetTextColor(r, g, b) assert(r and g and b); self.color = { r, g, b } end
function methods:SetVertexColor(r, g, b) assert(r and g and b); self.color = { r, g, b } end
function methods:SetColorTexture(r, g, b, a) assert(r and g and b); self.color = { r, g, b, a } end
function methods:GetStringWidth() return #(self.text or "") * 6.5 end
function methods:GetStringHeight() return 12 end
function methods:SetSize(w, h) assert(w and h); self.w, self.h = w, h end
function methods:SetWidth(w) assert(w); self.w = w end
function methods:SetHeight(h) assert(h); self.h = h end
function methods:GetHeight() return self.h end
function methods:ClearAllPoints() self.points = {} end
function methods:SetPoint(p, ...) self.points[p] = { ... } end
function methods:GetFrameLevel() return 1 end
function methods:CreateAnimationGroup() return newObject("AnimationGroup", self) end
function methods:SetFrameStrata(s) self.strata = s end
function methods:GetFrameStrata() return self.strata or "DIALOG" end
function methods:CreateTexture() return newObject("Texture", self) end
function methods:CreateFontString() return newObject("FontString", self) end
function methods:SetTexture(t) self.texture = t end
function methods:GetParent() return self.parent end
function methods:GetScript(n) return self.scripts[n] end
function methods:GetWidth() return self.w end
function methods:GetCenter() return 200, 200 end
function methods:GetEffectiveScale() return 0.5 end
function methods:RegisterForClicks(...) self.clicks = table.concat({ ... }, " ") end
function methods:UnregisterEvent(e) self.events[e] = nil end
function methods:RegisterEvent(e) self.events = self.events or {}; self.events[e] = true end
function templates.DefaultPanelFlatTemplate(f)
    f.NineSlice, f.Bg, f.TitleContainer = newObject("Frame", f), newObject("Texture", f), newObject("Frame", f)
    f.TitleContainer.TitleText = newObject("FontString", f)
end
function templates.UIPanelCloseButtonDefaultAnchors() end
function templates.UIPanelButtonTemplate() end
function CreateFrame(kind, name, parent, template)
    local f = newObject(kind, parent)
    if template then assert(templates[template], template)(f) end
    if name then _G[name] = f end
    frames[#frames + 1] = f
    return f
end
function Mixin(o, ...)
    for _, m in ipairs({ ... }) do for k, v in pairs(m) do o[k] = v end end
    return o
end
function templates.NineSlicePanelTemplate() end
NineSliceUtil = { ApplyLayoutByName = function() end }
HIGHLIGHT_FONT_COLOR = { GetRGB = function() return 1, 1, 1 end }
strmatch = string.match
function securecallfunction(f, ...) return f(...) end
UIParent = newObject("Frame")
GameTooltip = newObject("GameTooltip")
Minimap = newObject("Frame"); Minimap.w, Minimap.h = 140, 140
cursor = { 0, 0 }
function GetCursorPosition() return unpack(cursor) end
function GameTooltip:SetOwner() self.lines = {} end
function GameTooltip:AddLine(t) table.insert(self.lines, t) end
GameTooltip_Hide = function() GameTooltip:Hide() end
UISpecialFrames, SlashCmdList, StaticPopupDialogs = {}, {}, {}
function StaticPopup_Show(n) assert(StaticPopupDialogs[n]); popup = n end
function StaticPopup_Hide(n) if popup == n then popup = nil end end
function ReloadUI() reloads = reloads + 1 end
SOUNDKIT = { IG_MAINMENU_OPTION_CHECKBOX_ON = 856 }
function PlaySound(id) assert(id) end
PixelUtil = { SetHeight = function(f, h) f:SetHeight(h) end, SetWidth = function(f, w) f:SetWidth(w) end }
-- WoW's xpcall passes arguments on. Errors stop the test, unless it expects them
-- and sets `errors` to a list that collects them.
local plainXpcall = xpcall
function xpcall(f, handler, ...)
    if not errors then return true, f(...) end
    local args, n = { ... }, select("#", ...)
    return plainXpcall(function() return f(unpack(args, 1, n)) end, handler)
end
function CallErrorHandler(e) table.insert(errors, e) end
C_Timer = {
    After = function(_, f) timers[#timers + 1] = f end,
    NewTicker = function(_, f)
        local t = { f = f }
        function t:Cancel() tickers[self] = nil end
        tickers[t] = true
        return t
    end,
}
function runTimers() local t = timers; timers = {}; for _, f in ipairs(t) do f() end end
function tick() local n = 0; for t in pairs(tickers) do t.f(); n = n + 1 end return n end
function fire(event, ...)
    for _, f in ipairs(frames) do if f.events and f.events[event] then f:Fire("OnEvent", event, ...) end end
end
print = function() end
function InCombatLockdown() return combat end
function CreateColor(r, g, b, a) return { r = r, g = g, b = b, a = a, GetRGB = function() return r, g, b end } end
function UnitClass() return "Hunter", "HUNTER", 3 end
-- Like the game, this refuses a second argument that is not a color.
C_ClassColor = { GetClassColor = function(c, tint)
    assert(c == "HUNTER" and (tint == nil or type(tint) == "table"), "bad argument to GetClassColor")
    return CreateColor(0.67, 0.83, 0.45)
end }

-- The addons that LayoutWarden controls
missing = { ["KiraUI-Plugin"] = true, BigWigs = true, BlightfallHelper = true }
disabled = {}
C_AddOns = { IsAddOnLoaded = function(n) return n == "Blizzard_EditMode" end, DoesAddOnExist = function(n) return not missing[n] end,
    GetAddOnEnableState = function(n, character) assert(character == "Tester"); return disabled[n] and 0 or 2 end }
function UnitName() return "Tester" end
blizzardOpen, exwindOpen, unlocked, nsrtOpen = false, false, false, false
EditModeManagerFrame = newObject("Frame")
-- Like the game: no answer (nil) until an edit mode has been used
function EditModeManagerFrame:IsEditModeActive() return blizzardOpen or nil end
EditModeManagerFrame.onCloseCallback = function() blizzardOpen = false end
-- The game closes other windows when it opens edit mode
function ShowUIPanel(f) assert(f == EditModeManagerFrame); blizzardOpen = true; LayoutWardenPanel:Hide() end
ExwindTools = { UI = { IsEditModeActive = function() return exwindOpen or nil end,
    ToggleEditMode = function(_, s) assert(type(s) == "boolean"); exwindOpen = s end } }
-- Like the real one: the first LoadUI starts building the UI over several frames and returns
-- false. TogglePreviewMode only exists once the UI addon is loaded.
nsrtBroken = false
NorthernSkyRaidTools = {
    LoadUI = function(self)
        if nsrtBroken then return false end
        if not self.NSUI then
            self.NSUI = { Initializing = true }
            self.TogglePreviewMode = function() nsrtOpen = not nsrtOpen; self.IsInPreview = nsrtOpen end
        end
        return not self.NSUI.Initializing
    end,
    RunWhenUIReady = function(self, action)
        if self:LoadUI() then return action() end
        self.NSUI.PendingActions = self.NSUI.PendingActions or {}
        table.insert(self.NSUI.PendingActions, action)
    end,
}
function nsrtReady()
    local ui = NorthernSkyRaidTools.NSUI
    ui.Initializing = false
    for _, action in ipairs(ui.PendingActions or {}) do action() end
    ui.PendingActions = nil
end
'''

ELLESMERE = r'''
skinned = {}
local S = setmetatable({}, { __index = function(_, k) error("EUI has no " .. k) end })
for _, k in ipairs({ "Panel", "Shell", "FadeNineSlice", "Button", "StateButtonLabel", "CloseButton", "White" }) do
    S[k] = function(frame) assert(frame, k); skinned[k] = (skinned[k] or 0) + 1 end
end
accent = { 0, 1, 0.6 }
S.GetAccentColor = function() return unpack(accent) end
S.OnLooksChanged = function(f) looksChanged = f end
EllesmereUI = {
    RegisterSkin = function(name, f) skinName, skin = name, function() f(S) end end,
    IsUnlockModeActive = function() return unlocked or nil end,
    ToggleUnlockMode = function() unlocked = not unlocked end,
}
'''


class Client:
    """LayoutWarden, loaded in the order of its .toc file."""

    def __init__(self, setup="", ellesmere=False):
        self.lua = lupa.LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute(PRELUDE)
        self.lua.execute(ELLESMERE if ellesmere else "missing.EllesmereUI = true")
        self.lua.execute(setup)
        self.g = self.lua.globals()
        self.ns = self.lua.table()
        run = self.lua.eval("function(s, n, ns) return assert(loadstring(s, '@' .. n))('LayoutWarden', ns) end")
        for line in (ROOT / "LayoutWarden.toc").read_text(encoding="utf8").splitlines():
            if line.strip() and not line.startswith("#"):
                run((ROOT / line.replace("\\", "/")).read_text(encoding="utf8"), line, self.ns)
        self.g.fire("ADDON_LOADED", "SomeOtherAddon")
        self.g.fire("ADDON_LOADED", "LayoutWarden")
        self.g.fire("PLAYER_LOGIN")
        self.panel = self.ns.panel

    def toggle(self):
        self.g.SlashCmdList.LAYOUTWARDEN("")

    def cards(self):
        return list(self.panel.cards.values())

    def card(self, name):
        return next(c for c in self.cards() if c.name.text == name)

    def click(self, frame, button="LeftButton"):
        frame.Fire(frame, "OnClick", button)


def check(label, ok, detail=""):
    print(("ok    " if ok else "FAIL  ") + label + (f"  [{detail}]" if not ok and detail != "" else ""))
    if not ok:
        check.failed = True


check.failed = False


def finish():
    raise SystemExit(1 if check.failed else 0)
