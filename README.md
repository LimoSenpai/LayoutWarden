# LayoutWarden

Opens and closes the edit modes of Blizzard and supported addons from one panel. This is an early version.

## Use

- `/layoutwarden` opens the panel. `/editmodehub` and `/emhub` work too.
- Click the cards of the addons you want, then use **Open selected** and **Close selected**.
- Each card shows whether that edit mode is open. Addons you don't have show as Not installed.
- With EllesmereUI installed, **Settings** has a switch to match its look or keep the game's own.

## Tests

`pip install lupa`, then `python tests/test_layoutwarden.py` runs the addon in a small simulated WoW.
