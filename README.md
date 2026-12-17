# Omarchy Steam

Click the Steam icon on your Omarchy bar to see installed games. Click a title to launch it through Steam.

## Install

Run this in a terminal on an Omarchy desktop with Shell plugin support, Python 3, and the native Steam client (`steam` on your PATH).

```bash
omarchy plugin add https://github.com/DanielCoffey1/omarchy-steam.git --enable --yes
```

This adds the widget to the right side of the bar. Omit `--yes` to review the trust prompt and choose placement interactively. Omarchy plugins run with your user permissions.

## How it works

- Opening the menu scans Steam's local library folders, including additional drives. Game icons come from local desktop icons or Steam's artwork cache.
- Installed games appear alphabetically. The scanner filters common Steam runtimes and Proton versions by name. Some tools may still appear.
- Incomplete downloads appear dimmed. While the menu is open, progress refreshes every three seconds if a download is listed. A tilde (~) marks an estimate based on unpacked files, which can differ from Steam's network progress.
- The widget launches games with `steam -applaunch`. It sends no library data to external services.

## Update or remove

For installations managed by Omarchy, run the appropriate command below.

```bash
omarchy plugin update danielcoffey1.steam
```

```bash
omarchy plugin remove danielcoffey1.steam
```

## Migrating from version 1.0.0

The plugin ID changed in 1.1.0. If you installed version 1.0.0, remove the old widget with the command below and then run the install command above. Save any local edits first.

```bash
omarchy plugin remove daedra.steam
```
