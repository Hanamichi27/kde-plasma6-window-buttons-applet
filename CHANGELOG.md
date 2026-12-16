# Changelog

[Italiano](CHANGELOG.it.md)

## 2.1.2 (2026-12-16)

### Fixed
- After closing a maximized window the widget did not hide: it stayed as an empty slot, visible on panels that draw a background behind widgets.

## 2.1.1 (2026-12-16)

### Added
- Translation template (`po/template.pot`) and instructions for translators in the README.

## 2.1.0 (2026-12-16)

### Added
- Optional circle behind the buttons, with its own color and size, for panels whose color is close to the one of the button symbols (General page). Off by default.

## 2.0.1 (2026-12-16)

### Fixed
- The website link on the About page points to the widget repository.
- Removed the "send an email" button on the About page: there is no contact address.

## 2.0.0 (2026-12-16)

### Changed
- New identifier: `io.github.hanamichi27.windowbuttons` (it was `org.kde.windowbuttons`). The widget installs as a new one: add it to the panel again and redo your settings.

## 1.4.0 (2026-12-16)

### Added
- Translation support: English is the source language and Italian is included. The widget follows the system language and falls back to English.
- Translation sources are in `po/`, compiled catalogs in `contents/locale/`.

## 1.3.1 (2026-12-16)

### Fixed
- "Hide the titlebar of maximized windows": when turned on, windows that are already maximized are restored and maximized again, so they lose the titlebar right away. Minimized windows are not touched.

## 1.3.0 (2026-12-16)

### Added
- Tooltips on the buttons, with the action and the window title.
- Middle click on the maximize button maximizes vertically, right click horizontally. It uses the KWin shortcuts after activating the window.
- Behavior page: two checkboxes to turn these features off (on by default).

## 1.2.0 (2026-12-16)

### Added
- General page: "Show the window title" next to the buttons, with an adjustable maximum width. Off by default, horizontal panels only.

## 1.1.0 (2026-12-16)

### Added
- Behavior page: "Hide the titlebar of maximized windows" is now available. It needs `kreadconfig6`, `kwriteconfig6`, `dbus-send` and the `plasma5support` module. This is a KWin setting and stays enabled even if the widget is removed.

## 1.0.1 (2026-12-16)

### Fixed
- "A maximized window is visible" can now be applied.
- "Active window per screen" now has an effect.

## 1.0.0 (2026-12-16) - Plasma 6.8.2 compatibility

Based on the original version 0.16.1.

### Fixed
- "Colors" and "Decoration" drop-down lists now scroll; the extra entries used to be drawn on top of each other.
- The "Decoration" list shows the decoration actually in use.
- Colors and decoration are saved also when chosen with the keyboard.
