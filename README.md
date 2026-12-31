# Bagja Shell

> **Less remembering. More doing.**

![A Bagja desktop with six wallpapers below it. As each wallpaper is picked, the bars, panels and dock take on its colors](Screenshots/showcase.webp)

<sub>Pick a wallpaper. The whole shell follows.</sub>

Bagja (meaning "happy" in Sundanese) is a custom, adaptive Linux shell environment. It merges the speed of keyboard-driven workflows with the visual convenience of docks and start menus.

Built to minimize cognitive load, Bagja adapts to your energy levels—not the other way around.

## Why Bagja?

Strict keyboard workflows (tiling WMs) are fast but demand high working memory. Monolithic desktop environments are visually easy but bloated.

As someone with ADHD, my energy and focus fluctuate. I needed a system built on the UX principle of **Recognition over Recall**. Bagja solves the "Desktop Trilemma":

1. **High Energy:** Use full keybinds. Fast, efficient, hands never leave the keyboard.
2. **Medium Energy:** Forgot a keybind? Use the **Bottom Dock** (macOS style) for quick, visual muscle-memory access.
3. **Low Energy / Burnout:** Forgot what packages you even have installed? Open the **GUI Start Menu** (Windows style) to visually browse everything.

No cheat sheets. No monolithic bloatware. Just an engineered, modular workflow.

## Core Features

- **Adaptive Friction:** Seamlessly switch between keyboard-centric navigation and mouse-driven GUI without changing sessions.
- **Visual Anchor:** A minimalist bottom dock for your daily drivers.
- **Universal Entry Point:** A comprehensive start menu linked to the dock for total system discoverability.
- **Modular Architecture:** Built from independent components. If one module crashes, the rest of the shell keeps running.

## Gallery

| | |
|:---:|:---:|
| ![Start menu open on a misty forest wallpaper](Screenshots/start-menu.webp)<br>**Start menu** | ![System view with CPU, memory, disk, network and battery](Screenshots/system.webp)<br>**System view** |
| ![Dashboard with clock, weather, system stats, pomodoro bonsai and calendar](Screenshots/dashboard.webp)<br>**Dashboard** | ![Quick settings with a notification in the corner below](Screenshots/quick-settings.webp)<br>**Quick settings and notifications** |
| ![Profile view in light mode](Screenshots/profile-light.webp)<br>**Profile, light mode** | ![Wallpaper picker on the right edge](Screenshots/wallpaper-picker.webp)<br>**Wallpaper picker** |

<sub>Previews are rendered from the shell's own QML with sample data.</sub>

## Visual Style

- **One body.** Bars and panels share a single screen-sized gradient, and panels grow out of the bar as one shape.
- **Colors from your wallpaper.** Pick the engine in Settings: `warnaza` samples the image directly, `m3wal` builds a Material You palette with several variants, including monochrome.
- **Readable on any wallpaper.** Brightness and saturation stay within limits, so the gradient is always visible and the text always has contrast.
- **Pomodoro bonsai.** It grows while you focus and blooms when the session ends.

To adjust the look, edit `.config/quickshell/Theme.qml`. `gradientStrength` controls how strong the gradient is (default `0.7`), and the bar size, corner radius, and animation time are in the same file.

## Keybinds

These work in both Hyprland and niri.

| Keys | Action |
|---|---|
| `Super` + `D` | App launcher |
| `Super` + `Tab` | Workspace overview |
| `Super` + `C` | Clipboard history |
| `Super` + `Shift` + `B` | Wallpaper picker |
| `Super` + `L` | Lock screen |
| `Super` + `Shift` + `E` | Power menu |

## Known Issues

> ⚠️ Some panel modules are still buggy and unstable. Expect rough edges.

## Tech Stack

- **Compositor:** Hyprland or niri (Wayland)
- **Bar / Dock / Widgets:** Quickshell
- **Color engines:** warnaza and m3wal (Material You)
- **Shell:** Fish

## Requirements

- Arch Linux (or Arch-based distro)
- A running TTY or minimal desktop to run the installer

## Installation

```bash
git clone https://github.com/MDiaznf23/bagja-shell.git
cd bagja-shell
./install.sh
```

The script will:

1. Install `yay` if not present
2. Install all dependencies via pacman and AUR
3. Set fish as the default shell
4. Copy dotfiles to `~/.config` (existing config backed up to `~/.config.bak`)
5. Copy wallpapers to `~/Pictures/Wallpapers`
6. Generate initial color scheme via m3wal
7. Enable pipewire and NetworkManager services

Re-login after installation to apply all changes.
