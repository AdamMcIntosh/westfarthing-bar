# Westfarthing Bar Widget (`westfarthing.bar`)

![Westfarthing bar widget preview](preview.png)

Native Omarchy 4.5 / 4.6+ Quickshell bar widget providing **Owl** keep-awake controls (`30m`, `1h`, `2h`, `∞`) with a live minute countdown and a categorized `PopupCard` quick-launcher for the 30-tool [Westfarthing](https://github.com/AdamMcIntosh/westfarthing) desktop utility suite.

![Timed watch, right-click indefinite toggle, and light/Arabic RTL states](docs/bar-states.png)

## Features

- **Zero idle overhead:** Starts zero timers and zero child processes while Owl is off.
- **Owl — Keep Awake:** Left-click to pick `30m`, `1h`, `2h`, or `∞` (`Stop` to release), or **right-click** the bar icon to quick-toggle indefinite keep-awake on or off. Holds a scoped `org.freedesktop.ScreenSaver` D-Bus inhibitor that releases automatically on timer expiry, stop, idle-service restart, or shell reload without altering your system power configuration.
- **Horizontal, vertical & transparent bars:** Displays `󰏒 30m` on horizontal bars and compact `󰏒` on vertical bars, following `root.barForeground`, `Commons.Color`, and `Style.duration()` across all Omarchy themes.
- **Categorized 29-tool quick-launcher + Magpie (with one-click suite installer):** Browse and launch tools across **Clipboard**, **Files**, **Windows**, **Input**, **Displays**, and **System**, or open the **Magpie** command palette. If `westfarthing` is not installed yet, the popup displays an **Install Westfarthing (30 tools)** button (`install-suite.sh`) that installs the official package or builds the pinned release into `~/.local` without modifying shell plugins or your dock (optional Firefly app-drawer dock integration is offered separately as a default-No opt-in and preserves any existing Firefly files).
- **Live localization & RTL:** Includes English (`en`), Danish (`da`), and mirrored Arabic (`ar`) catalogs via `Commons.Translations`.

## Dependencies

- **Required for Owl keep-awake:** `python` and `python-gobject` (`PyGObject` / `Gio` D-Bus bindings, preinstalled on standard Omarchy desktops).
- **For the 30-tool desktop suite:** [`westfarthing`](https://github.com/AdamMcIntosh/westfarthing) (`1.0.0+`). Click **Install Westfarthing (30 tools)** right inside the popup card (or run `./install-suite.sh`) after enabling the plugin to install all 30 utilities.

## Installation

Install and enable directly with the Omarchy CLI:

```sh
omarchy plugin add https://github.com/AdamMcIntosh/westfarthing-bar --enable
```

Place or move the widget on your bar at any time:

```sh
omarchy bar put westfarthing.bar --section right
omarchy bar move westfarthing.bar --after omarchy.tray
```

## Updating

```sh
omarchy plugin update westfarthing.bar
```

## Removal

Disable or completely remove the plugin with:

```sh
omarchy plugin disable westfarthing.bar
omarchy plugin remove westfarthing.bar
```

No system files or Omarchy defaults outside your bar layout entry are modified.

## License

[MIT](LICENSE)
