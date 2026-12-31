# LayoutWarden

Opens and closes the edit modes of Blizzard and supported addons from one panel.

## Use

- With EllesmereUI DataBars or another data broker display, you can also add LayoutWarden to a bar from its list of plugins.
- The minimap button or `/layoutwarden` opens the panel. `/editmodehub` and `/emhub` work too.
- Right-click the minimap button for the settings, and drag it to move it. You can turn it off in **Settings**.
- Click the cards of the addons you want, then use **Open selected** and **Close selected**.
- Each card shows whether that edit mode is open. Addons you don't have are listed under **More addons**, and addons you turned off show as Disabled.
- With EllesmereUI installed, **Settings** has a switch to match its look or keep the game's own.
- With LimoUI installed, the settings are on LayoutWarden's page in the LimoUI window.
- After an update, a "What's new" window shows the changes. **Release notes** in the settings opens it again.

## Tests

`pip install lupa`, then `python tests/test_layoutwarden.py` and `python tests/test_minimap.py` run the addon in a small simulated WoW.
