# Changelog

Changes since the last release go under Unreleased and become the release notes.

## Unreleased

- Edit Mode Hub is now **LayoutWarden**. Open it with `/layoutwarden`; `/editmodehub` and `/emhub` still work.
- WoW names saved settings after the addon folder. To keep your settings, close WoW and copy `EditModeHub.lua` to `LayoutWarden.lua` in `WTF\Account\<account>\SavedVariables`.
- The panel has a new look that matches CraftWright: your addons are cards in two columns, and the color is that of your class.
- With EllesmereUI the panel follows its look. **Settings** has a switch to turn that off.
- A minimap button, on by default. Click it to open or close the panel, right-click it for the settings, and drag it around the minimap to move it. You can turn it off in **Settings**.
- Click anywhere on a card to select the addon. Addons you don't have come last.
- The panel shows on its own when an edit mode is opened or closed, so the Refresh button is gone.
- The window grows with the number of supported addons.
- Fixed: Northern Sky Raid Tools did not open on the first try after a login or `/reload`.
- Fixed: on Priest and Rogue, the white knob of a switch that is on was hard to see. It is dark now.
