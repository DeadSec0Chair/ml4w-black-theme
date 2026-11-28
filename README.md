# ML4W Black

My **personal** ML4W config tweaks. Nothing more.

![Preview](screenshots/preview.png)

This is not an official theme, not a polished release, and not affiliated with ML4W. It is just the setup I use on my own machine, shared in case someone likes the look. Use it at your own risk.

## What it changes

A flat, square, modern-black look (inspired by Omarchy):

| Part | Change |
|---|---|
| **Hyprland windows** | 1px border, light-gray active / dark inactive, gaps 5/10, square corners |
| **Quickshell statusbar** | Fixed black palette (ignores wallpaper colors), square pill, bar gap matched to the window gap |
| **Waybar** | Extra theme called **Black Minimal** (flat i3/dwm-style workspaces, one persistent workspace, search icon on the app menu) |

## Requirements

- [ML4W dotfiles](https://github.com/mylinuxforwork/dotfiles) with Hyprland (Lua config) and Quickshell
- bash, sed, GNU coreutils

The installer checks for ML4W first and stops if it is not found.

## Install

```bash
git clone https://github.com/DeadSec0Chair/ml4w-black-theme.git
cd ml4w-black-theme
./install.sh
```

Or non-interactive:

```bash
./install.sh install -y
```

Then pick **Black Minimal** in the ML4W waybar theme switcher (`SUPER` + `CTRL` + `T`).

## Backup and restore

The first install saves your original files to `~/.local/share/ml4w-black/backup-original`. It is only taken once, so running the installer again never overwrites your original setup.

To put everything back:

```bash
./install.sh restore
```

If you are using the Black Minimal waybar theme, switch to another one before restoring.

## Files touched

```
~/.config/hypr/conf/windows/{default,border-2,border-2-reverse}.lua
~/.config/hypr/conf/decorations/*.lua              (rounding only)
~/.config/quickshell/CustomTheme/Theme.qml
~/.config/quickshell/StatusbarApp/StatusbarWindow.qml   (windowGap only)
~/.config/ml4w-statusbar/config.json                    (pill.radius only)
~/.config/waybar/themes/ml4w-black/                     (new theme)
```

## Notes

- Only the three window styles above are edited. If you switch to another window style in ML4W (glass, transparent, ...), it keeps its original look.
- If you change `gaps_out` in Hyprland, set `windowGap` in `StatusbarWindow.qml` to the same number, or the statusbar will look too close to the windows.
- ML4W updates may overwrite some of these files. Run `./install.sh install` again to re-apply.
- Tested only on my own setup. Your ML4W version may differ.

## License

Do whatever you want with it.
