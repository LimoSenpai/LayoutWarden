# Changelog

Changes since the last release go under Unreleased and become the release notes.

## Unreleased

Version 1.2.1.

- A **More addons** button on the panel lists the supported addons you don't have.
- New: BigWigs (its bar and message anchors) and BlightfallHelper can be opened and closed.
- The panel and its settings window are on the highest layer, so edit modes don't cover them.
- Addons you don't have are no longer listed in the panel. They used to show as "Not installed".
- An addon that is installed but turned off in the AddOns list shows as **Disabled**, not as "Status unknown", and can't be selected.
- If one addon fails to open or close, the others still do, and the panel names the one that failed.
- The minimap button's tooltip only offers dragging when the button can be dragged.

## 1.1.0 - 2026-12-30

- With LimoUI installed, LayoutWarden's settings are a page in the LimoUI window, and the panel's **Settings** button and the minimap button's right click open it. Without LimoUI nothing changes.
- LayoutWarden is now a data broker, so it can be added to EllesmereUI DataBars (in its Plugin list) and other broker displays. A click opens the panel, a right click the settings.

Also:

- A "What's new" window after an update, shared with the other LimoUI addons. **Release notes** in the settings opens it again.

LimoUI is a separate addon. It's on Wago first, and the CurseForge version will follow later when the review process is done.

## 1.0.0 - 2026-12-27

First release. Open and close the edit modes of your UI and addons from one panel.

- Supports Blizzard Edit Mode, EllesmereUI, ExwindTools, KiraUI-Plugin and Northern Sky Raid Tools (its reminder preview, which unlocks the anchors).
- Click the addons you want, then **Open selected** or **Close selected**.
- Each card shows whether that edit mode is open.
- Minimap button: click for the panel, right-click for the settings, drag to move it. You can turn it off.
- Class-colored look, which can follow EllesmereUI's if you have it.
- `/layoutwarden` also opens the panel.
