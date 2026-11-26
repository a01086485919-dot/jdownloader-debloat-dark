# JDownloader 2 – Debloat + Dark Mode

One double-click batch file that cleans up JDownloader 2 and switches it to a proper dark theme.

## What it does

- **Removes nags:** ad banner, Donate button, "Premium" alerts in the Speed/ETA/task columns, "Add Premium" status bar button, special-deal popups, flashing update button, update/reconnect bubble popups.
- **Dark mode:** sets the built-in **FlatLaf Dark** theme *and* writes `cfg\laf\FlatDarkLaf.json` so JDownloader's own tables and panels (download list, overview, LinkGrabber sidebar) are dark too, not just the menus.
- Closes JDownloader gracefully first (it rewrites its config on exit), **backs up `cfg`** to `cfg_backup_<timestamp>`, then restarts it.

Downloads, plugins, extraction and updates are untouched.

## Usage

1. Download `jdownloader-debloat-dark.bat`.
2. Double-click it.

Default install location is `%LOCALAPPDATA%\JDownloader 2`. For another location:

```bat
jdownloader-debloat-dark.bat "D:\Apps\JDownloader 2"
```

Safe to re-run (e.g. after an update resets something). Works with the PowerShell that ships with Windows; nothing to install.

On a fresh install, the first start after running it downloads the FlatLaf theme package automatically.

## Undo

Close JDownloader and copy the `cfg_backup_<timestamp>` folder back over `cfg`.
Or just change the theme in **Settings → User Interface → Look and Feel Theme**.

## Customizing colors

Edit the hex values (`#AARRGGBB`) in the `laf\FlatDarkLaf.json` section of the script.
