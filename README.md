# Westfarthing Bar Widget (`westfarthing.bar`)

![Westfarthing bar widget preview](preview.png)

Native Omarchy 4.5 / 4.6+ Quickshell bar widget providing **Owl** keep-awake controls (`30m`, `1h`, `2h`, `∞`) with configurable presets, ordered favorites, plugin settings, a live minute countdown, and a categorized `PopupCard` quick-launcher for the 30-tool [Westfarthing](https://github.com/AdamMcIntosh/westfarthing) desktop utility suite.

![Timed watch, right-click indefinite toggle, and light/Arabic RTL states](docs/bar-states.png)

## Features

- **Zero idle overhead:** Starts zero timers and zero child processes while Owl is off.
- **Owl — Keep Awake:** Left-click to pick `30m`, `1h`, `2h`, or `∞` (`Stop` to release), or **right-click** the bar icon to quick-toggle indefinite keep-awake on or off. Holds a scoped `org.freedesktop.ScreenSaver` D-Bus inhibitor that releases automatically on timer expiry, stop, idle-service restart, or shell reload without altering your system power configuration.
- **Horizontal, vertical & transparent bars:** Displays `󰏒 30m` on horizontal bars and compact `󰏒` on vertical bars, following `root.barForeground`, `Commons.Color`, and `Style.duration()` across all Omarchy themes.
- **Categorized 29-tool quick-launcher + Magpie (with one-click suite installer):** Browse and launch tools across **Clipboard**, **Files**, **Windows**, **Input**, **Displays**, and **System**, or open the **Magpie** command palette. If `westfarthing` is not installed yet, the popup displays an **Install Westfarthing (30 tools)** button (`install-suite.sh`) that installs the official package or builds the pinned source snapshot into `~/.local` without modifying shell plugins or your dock (optional Firefly app-drawer dock integration is offered separately as a default-No opt-in and preserves any existing Firefly files).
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

Plugin controls save only their preferences in your bar layout entry. The optional suite installer installs the dependencies and suite described above.

## License

[MIT](LICENSE)

## Favorites and plugin settings

Open the bar popup and click **☆** beside a tool to add it to **Favorites**.
Favorites appear above the categories; click **★** to remove one. Open
**Plugin settings** to:

- Reorder favorites with the up/down arrows.
- Choose the category shown each time the popup opens.
- Choose right-click behavior: toggle indefinite Owl (the default), open the
  popup, open settings, or do nothing.
- Change the three Owl presets. Each button cycles through 15, 30, 60, 120,
  and 240 minutes. The indefinite and Stop controls remain available.
- Hide or show individual tools using the check/minus control. Hiding a tool
  also removes it from Favorites. This changes only this plugin's launcher;
  it does not uninstall an app or hide it from the desktop app drawer.

Changes save immediately through Omarchy's `updateEntryInline` settings API.
Preferences live in the `westfarthing.bar` layout entry in
`~/.config/omarchy/shell.json`, outside the plugin directory, so updating plugin
files preserves them. Existing unrelated entry settings are retained. An older
host without the settings API displays an explanation and disables editing.
The full Westfarthing suite is not required to configure the plugin.

The entry's optional `preferences` object looks like this (IDs are the stable
IDs in `BarModel.js`, not translated labels):

```json
{
  "favorites": ["bulk-rename", "color-picker"],
  "hidden": ["registry-preview"],
  "defaultCategory": "files",
  "rightClick": "toggle",
  "presets": [30, 60, 120]
}
```

Absent or malformed values fall back to defaults. Unknown and duplicate IDs are
ignored. Manually configured timer presets accept three whole-minute values
between 1 and 1440. Preferences never supply executable commands. Settings do
not start Owl automatically or alter an active Owl timer.

## Development checks

```sh
node --test tests/model.test.cjs
omarchy plugin validate .
# On an Omarchy desktop with Quickshell and QtTest installed:
tests/run-ui.sh
BAR_TEST_LANGUAGE=ar tests/run-ui.sh
BAR_TEST_LANGUAGE=da BAR_TEST_DARK=1 tests/run-ui.sh
# Full widget persistence and popup check (requires a Wayland desktop):
BAR_TEST_CASE=widget BAR_TEST_PLATFORM=wayland tests/run-ui.sh
```

The UI fixtures use isolated windows and mock settings storage; they never
write the desktop's real preferences or start an Owl inhibitor. The native
widget check briefly opens a separate popup. Tests cover mouse and keyboard
controls, favorite ordering and visibility, malformed settings, Qt list
restoration, preservation of unrelated settings, and settings-write errors.
The model checks run in CI; desktop checks require the Omarchy shell.

## Bowerbird saved profiles

The popup's **Bowerbird — Saved profiles** button opens the full application's
Profiles page directly. The updated suite can bundle wallpaper files, custom
launcher entries, Hyprland keyboard shortcuts, and a selected WoW version's
`WTF` and `Interface` folders. The app provides export/import, reviewed file
restoration, backups, and undo. Choose the WoW version folder in Bowerbird and
close WoW before saving/restoring. File bundles may contain private account and
addon data; restoring shortcuts/addons requires a trust confirmation.

This feature lives in the full app; updating only this plugin does not upgrade
an already installed suite. See the suite's desktop-settings guide for bundle
limits and restore behavior. The source installer pins a suite commit containing
this support. The plugin keeps no copies of WoW files or credentials.
