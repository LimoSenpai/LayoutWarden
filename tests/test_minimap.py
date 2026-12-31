"""The minimap button and its setting."""
import math

from wow import Client, check, finish

near = lambda a, b: all(abs(x - y) < 0.01 for x, y in zip(a, b))
center = lambda button: list(button.points.CENTER.values())[2:]
spot = lambda angle, radius=75: [radius * math.cos(math.radians(angle)), radius * math.sin(math.radians(angle))]

c = Client("EditModeHubDB = { selected = { exwind = true } }")
g, panel, b = c.g, c.panel, c.g.LayoutWardenMinimapButton
check("shown by default, with LayoutWarden's icon", b.visible and b.icon.texture == "Interface\\AddOns\\LayoutWarden\\Media\\minimap.tga")
check("settings from before the button stay", g.EditModeHubDB.selected.exwind is True)
check("it takes left and right clicks", b.clicks == "LeftButtonUp RightButtonUp")
check("it sits just outside the edge", near(center(b), spot(260)), center(b))

c.click(b)
check("a click opens the panel", panel.visible)
c.click(b)
check("a second click closes it", not panel.visible)
c.click(b, "RightButton")
settings = c.ns.settingsWindow
check("a right-click opens the settings, not the panel", settings.visible and not panel.visible)
c.click(b, "RightButton")
check("a second right-click closes them", not settings.visible)

b.Fire(b, "OnEnter")
check("the tooltip explains every click", g.GameTooltip.text == "LayoutWarden" and len(g.GameTooltip.lines) == 3)
b.Fire(b, "OnDragStart")
g.cursor = c.lua.table(100, 500)  # Straight up from the middle of the minimap, at half scale
b.Fire(b, "OnUpdate")
check("dragging moves it along the edge and saves the place", near(center(b), [0, 75]) and abs(g.EditModeHubDB.minimap.angle - 90) < 0.01, center(b))
g.GameTooltip.text = None
b.Fire(b, "OnEnter")
check("no tooltip while dragging", g.GameTooltip.text is None)
b.Fire(b, "OnDragStop")
check("letting go stops it", b.scripts.OnUpdate is None)
g.Minimap.SetSize(g.Minimap, 200, 200)
g.Minimap.Fire(g.Minimap, "OnSizeChanged")
check("it follows the size of the minimap", near(center(b), [0, 105]), center(b))

c.click(settings.minimapSwitch)
check("the setting hides it and is saved", not b.visible and g.EditModeHubDB.minimap.shown is False)
c.click(settings.minimapSwitch)
check("and brings it back in its place", b.visible and near(center(b), [0, 105]))

c = Client("EditModeHubDB = { minimap = { shown = false, angle = 10 } }")
check("turned off stays off after a restart, but the button exists", not c.g.LayoutWardenMinimapButton.visible and c.g.EditModeHubDB.minimap.angle == 10)
c = Client('function GetMinimapShape() return "SQUARE" end EditModeHubDB = { minimap = { shown = true, angle = 45 } }')
check("on a square minimap it sits in the corner", near(center(c.g.LayoutWardenMinimapButton), [75, 75]))

# Another addon that collects minimap buttons into a window of its own
c = Client()
b = c.g.LayoutWardenMinimapButton
b.parent = c.lua.eval('CreateFrame("Frame")')
b.Fire(b, "OnEnter")
b.Fire(b, "OnDragStart")
check("a collected button offers no dragging", len(c.g.GameTooltip.lines) == 2 and b.scripts.OnUpdate is None)

# EllesmereUI places minimap buttons itself
c = Client("""relayouts = 0
function _EBS_ManagesAddonButton() return true end
function _EBS_RelayoutAddonButtons() relayouts = relayouts + 1 end""", ellesmere=True)
g, b = c.g, c.g.LayoutWardenMinimapButton
check("EllesmereUI places it", b.visible and len(b.points) == 0 and g.relayouts == 1)
b.Fire(b, "OnEnter")
check("then the tooltip doesn't offer dragging", len(g.GameTooltip.lines) == 2)
b.Fire(b, "OnDragStart")
check("and dragging does nothing", b.scripts.OnUpdate is None)
c.click(b, "RightButton")
check("Settings has both switches", c.ns.settingsWindow.minimapSwitch and c.ns.settingsWindow.matchSwitch)
c.click(c.ns.settingsWindow.minimapSwitch)
check("hiding it tells EllesmereUI to close the gap", not b.visible and g.relayouts == 2)
finish()
