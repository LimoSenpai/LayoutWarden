from wow import Client, check, finish

rgb = lambda t: [round(v, 2) for v in list(t.values())[:3]]
status = lambda c, name: c.card(name).status.text
SELECTED = 'EditModeHubDB = { selected = { blizzard = true, exwind = true, ["northern-sky"] = true, kira = true } }'

# The game's own look, without EllesmereUI
c = Client(SELECTED)
g, panel = c.g, c.panel
check("new and old commands work", [g.SLASH_LAYOUTWARDEN1, g.SLASH_LAYOUTWARDEN2, g.SLASH_LAYOUTWARDEN3] == ["/layoutwarden", "/editmodehub", "/emhub"])
check("starts closed and does nothing in the background", not panel.visible and g.tick() == 0)
c.toggle()
check("the command opens the panel", panel.visible)
check("Escape closes the panel", "LayoutWardenPanel" in list(g.UISpecialFrames.values()))
check("an edit mode not used yet shows as Closed", [status(c, n) for n in ("Blizzard Edit Mode", "ExwindTools")] == ["Closed"] * 2)
names = [card.name.text for card in c.cards()]
check("addons you don't have are not listed", names == ["Blizzard Edit Mode", "ExwindTools", "Northern Sky Raid Tools"], names)
check("names fit on their cards", all(k.name.GetStringWidth(k.name) + 44 <= k.w for k in c.cards()))
last = c.cards()[-1]
check("the last card ends above the buttons", -last.points.TOPLEFT[2] + last.h < panel.h - 14 - 22, panel.h)
check("the accent is the class color", rgb(c.card("ExwindTools").check.color) == [0.67, 0.83, 0.45])
c.click(panel.settingsButton)
check("without EllesmereUI, Settings only has the minimap button", c.ns.settingsWindow.minimapSwitch and c.ns.settingsWindow.matchSwitch is None)
c.click(panel.settingsButton)

c.click(panel.closeButton)
check("Close on a fresh login opens nothing", not (g.blizzardOpen or g.exwindOpen or g.nsrtOpen))
c.click(panel.openButton)
check("Northern Sky waits for its UI on the first try", not g.nsrtOpen and not panel.message.visible)
g.nsrtReady()
check("Open opens all selected", g.blizzardOpen and g.exwindOpen and g.nsrtOpen)
g.runTimers()
check("the panel comes back after Blizzard's edit mode", panel.visible and status(c, "Blizzard Edit Mode") == "Open")
check("on the highest layer, above the edit modes", panel.GetFrameStrata(panel) == "TOOLTIP")
g.exwindOpen = False
g.tick()
check("closing Exwind elsewhere is noticed", status(c, "ExwindTools") == "Closed")
c.click(panel.closeButton)
check("Close closes all and reopens nothing", not (g.blizzardOpen or g.exwindOpen or g.nsrtOpen))

exwind = c.card("ExwindTools")
c.click(exwind)
check("a click clears the card and is saved", not exwind.selected and not exwind.check.visible and g.EditModeHubDB.selected.exwind is False)
c.click(panel.openButton)
check("a cleared addon stays closed", not g.exwindOpen and g.nsrtOpen)
g.runTimers()
c.click(panel.closeButton)

height = panel.h
g.combat = True
c.click(panel.openButton)
check("nothing opens in combat, and it says why", not g.blizzardOpen and "combat" in panel.message.text and panel.h > height)
g.combat = False
c.toggle()
check("closing stops the updates", g.tick() == 0)
c.toggle()
check("the old message is gone", not panel.message.visible and panel.h == height)
for card in c.cards():
    if card.selected:
        c.click(card)
c.click(panel.openButton)
check("with nothing selected it says what to do", "Click the addons" in panel.message.text)
g.ExwindTools = None
g.tick()
exwind.Fire(exwind, "OnEnter")
check("a problem is on the card and explained in the tooltip", exwind.status.text == "Not available" and "ExwindCore" in g.GameTooltip.lines[1])

# Northern Sky Raid Tools, first use after a login
NSRT = 'EditModeHubDB = { selected = { ["northern-sky"] = true } }'
c = Client(NSRT)
c.toggle()
c.click(c.panel.openButton)
c.click(c.panel.openButton)
c.g.nsrtReady()
check("two impatient clicks still open Northern Sky", c.g.nsrtOpen)
c.click(c.panel.closeButton)
c.click(c.panel.openButton)
check("after the first time it opens at once", c.g.nsrtOpen)
c = Client(NSRT)
c.toggle()
c.click(c.panel.openButton)
c.click(c.panel.closeButton)
c.g.nsrtReady()
check("Close while it loads keeps it closed", not c.g.nsrtOpen)
c = Client(NSRT)
c.g.nsrtBroken = True
c.toggle()
c.click(c.panel.openButton)
check("a UI that can't load is reported", "could not be loaded" in c.panel.message.text)

# EllesmereUI's look
c = Client("EditModeHubDB = { selected = { ellesmere = true } }", ellesmere=True)
g, panel = c.g, c.panel
c.toggle()
check("EllesmereUI gets the addon's name", g.skinName == "LayoutWarden")
g.skin()
check("EllesmereUI paints the window and buttons", g.skinned.Shell == 1 and g.skinned.Button == 4, dict(g.skinned.items()))
check("the accent is EllesmereUI's", rgb(c.card("EllesmereUI").check.color) == [0, 1, 0.6])
g.accent = c.lua.table(1, 0, 0)
g.looksChanged()
check("the accent follows a change", rgb(c.card("EllesmereUI").check.color) == [1, 0, 0])
c.click(panel.openButton)
check("EllesmereUI unlocks", g.unlocked and status(c, "EllesmereUI") == "Open")
c.click(panel.settingsButton)
settings = c.ns.settingsWindow
check("Settings opens and is painted too", settings.visible and g.skinned.Shell == 2)
c.click(settings.matchSwitch)
check("turning the look off asks for a reload", g.EditModeHubDB.matchEllesmere is False and g.popup == "LAYOUTWARDEN_RELOAD_LOOK")
c.click(settings.matchSwitch)
check("turning it back on takes the question away", g.EditModeHubDB.matchEllesmere is True and g.popup is None)
c.click(panel.settingsButton)
check("a second click closes Settings", not settings.visible)

c = Client("EditModeHubDB = { matchEllesmere = false }", ellesmere=True)
check("with the look turned off EllesmereUI is not asked", c.g.skin is None and c.panel.settingsButton is not None)
c.toggle()
check("the panel still opens then", c.panel.visible)
c.click(c.panel.settingsButton)
check("and Settings can turn the look on again", c.ns.settingsWindow.matchSwitch.points.RIGHT is not None)

# With LimoUI, the settings are a page in its window
LIMOUI = """opened = {}
LimoUIWindow = { visible = false, IsShown = function(self) return self.visible end }
function LimoUI_TogglePage(folder)
    opened[#opened + 1] = folder
    LimoUIWindow.visible = not LimoUIWindow.visible
end"""
c = Client(LIMOUI)
g, panel = c.g, c.panel
c.toggle()
c.click(panel.settingsButton)
check("with LimoUI the settings open there, not behind the panel", g.opened[1] == "LayoutWarden" and g.LimoUIWindow.visible and not panel.visible and g.LayoutWardenSettings is None)
c.toggle()
c.click(panel.settingsButton)
check("Settings on the panel never closes the LimoUI window", g.LimoUIWindow.visible and not panel.visible)
c.click(g.LayoutWardenMinimapButton, "RightButton")
check("a right-click on the minimap button toggles the page", not g.LimoUIWindow.visible)
page = g.LimoUIPages.LayoutWarden
minimap, match = page.groups[1].options[1], page.groups[1].options[2]
minimap.set(False)
check("the page turns the minimap button off", not minimap.get() and not g.LayoutWardenMinimapButton.visible)
check("without EllesmereUI the look switch needs no reload", not match.reload)
page.open()
check("the page opens the panel", panel.visible)

c = Client(ellesmere=True)
match = c.g.LimoUIPages.LayoutWarden.groups[1].options[2]
match.set(False)
check("the page stores the look setting and leaves the reload to LimoUI", match.reload and not match.get() and c.g.EditModeHubDB.matchEllesmere is False and c.g.popup is None)

# An addon that is installed but switched off in the AddOns list
c = Client('disabled.NorthernSkyRaidTools = true; NorthernSkyRaidTools = nil; EditModeHubDB = { selected = { ["northern-sky"] = true, exwind = true } }')
c.toggle()
nsrt = c.card("Northern Sky Raid Tools")
check("a disabled addon says so and can't be selected", nsrt.status.text == "Disabled" and nsrt.scripts.OnClick is None and not nsrt.selected and not nsrt.check.parent.visible)
check("it comes after the addons that can be used", c.cards()[-1].name.text == "Northern Sky Raid Tools")
c.click(c.panel.openButton)
check("opening skips it without a message", c.g.exwindOpen and not c.panel.message.visible)

# One addon that errors
c = Client('errors = {}; EditModeHubDB = { selected = { blizzard = true, exwind = true } } function ShowUIPanel() LayoutWardenPanel:Hide(); error("changed API") end')
c.toggle()
c.click(c.panel.openButton)
c.g.runTimers()
check("the others still open", c.g.exwindOpen)
check("the panel names the one that failed", c.panel.visible and "Blizzard Edit Mode could not be opened." in c.panel.message.text)
check("the error still reaches the error handler", "changed API" in c.g.errors[1])

# The addons you don't have
c = Client()
c.toggle()
c.click(c.panel.moreButton)
more = c.panel.moreWindow
names = [row.name.text for row in more.rows.values()]
check("More addons lists what you don't have", more.visible and names == ["EllesmereUI", "KiraUI-Plugin", "BigWigs", "BlightfallHelper"], names)
c.click(c.panel.moreButton)
check("a second click closes it", not more.visible)
c.click(c.panel.moreButton)
c.toggle()
check("closing the panel closes it too", not more.visible)
c = Client("missing = {}", ellesmere=True)
check("with every addon installed there is no button", c.panel.moreButton is None)

# BigWigs and BlightfallHelper
ADDONS = '''missing.BigWigs, missing.BlightfallHelper = nil, nil
EditModeHubDB = { selected = { bigwigs = true, ["blightfall-helper"] = true } }
local listeners, coreOn, parts = {}, false, {}
BigWigsLoader = {
    RegisterMessage = function(owner, event, f) assert(owner ~= BigWigsLoader); listeners[event] = f end,
    SendMessage = function(_, event, part)
        -- The anchors only listen while the core is on
        if coreOn then anchorsOpen = event == "BigWigs_StartConfigureMode"; listeners[event](event, part) end
    end,
}
C_AddOns.LoadAddOn = function(n) parts[n] = true; return true end
BigWigs = { Enable = function() assert(parts.BigWigs_Core and parts.BigWigs_Plugins); coreOn = true end }
BlightfallHelper = { db = { locked = true } }
commands = {}
SlashCmdList.BLIGHTFALLHELPER = function(msg) commands[#commands + 1] = msg; BlightfallHelper.db.locked = msg == "lock" end'''
c = Client(ADDONS)
g, panel = c.g, c.panel
c.toggle()
both = ("BigWigs", "BlightfallHelper")
check("both start closed", [status(c, n) for n in both] == ["Closed"] * 2)
c.click(panel.openButton)
c.click(panel.openButton)
g.tick()
check("Open switches BigWigs on and unlocks both", g.anchorsOpen and [status(c, n) for n in both] == ["Open"] * 2)
g.BigWigsLoader.SendMessage(None, "BigWigs_StopConfigureMode", "Bars")
g.tick()
check("locking one part of BigWigs leaves it open", status(c, "BigWigs") == "Open")
g.anchorsOpen = True
c.click(panel.closeButton)
check("Close locks both", not g.anchorsOpen and [status(c, n) for n in both] == ["Closed"] * 2)
check("BlightfallHelper gets each command once", list(g.commands.values()) == ["unlock", "lock"], list(g.commands.values()))

# The shared "What's new" window
c = Client()
c.g.runTimers()
check("a new user sees no news", c.g.EditModeHubDB.seenVersion == "v1.1.0" and c.g.LimoUINewsWindow is None and not c.g.LimoUINews.waiting)
for ellesmere in (False, True):
    c = Client("EditModeHubDB = {}", ellesmere=ellesmere)
    if ellesmere:
        c.g.skin()
    c.g.runTimers()
    news = c.g.LimoUINews
    check(f"after an update the news opens (EllesmereUI: {ellesmere})", news.IsShowing(news, "LayoutWarden"))
    c.ns.ToggleNews()
    check("closing it marks it as seen", not news.IsShowing(news, "LayoutWarden") and c.g.EditModeHubDB.seenVersion == "v1.1.0")
c.click(c.panel.settingsButton)
c.click(c.ns.settingsWindow.newsButton)
check("Release notes in the settings opens it", c.g.LimoUINews.IsShowing(c.g.LimoUINews, "LayoutWarden"))

# The data broker entry
c = Client()
entry = c.lua.eval('LibStub("LibDataBroker-1.1"):GetDataObjectByName("LayoutWarden")')
check("data broker displays find it", entry.type == "launcher" and entry.label == "LayoutWarden" and entry.icon.endswith("icon.tga"))
entry.OnClick(None, "LeftButton")
check("a click on it opens the panel", c.panel.visible)
entry.OnClick(None, "RightButton")
check("a right click opens the settings", c.ns.settingsWindow.visible)
c.g.GameTooltip.SetOwner(c.g.GameTooltip)
entry.OnTooltipShow(c.g.GameTooltip)
check("its tooltip explains both clicks", len(c.g.GameTooltip.lines) == 3)
finish()
