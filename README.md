# Window Buttons

Close, minimize, maximize and other window buttons in a Plasma 6 panel, so that maximized windows can do without their titlebar.

## Features

- Close, minimize, maximize, keep above and "on all desktops" buttons, in the order you choose.
- Follows your window decoration and color scheme, or lets you pick others.
- Shown always, or only when there is an active, maximized or visible window.
- Slide animation or empty space when hidden.
- Optional window title next to the buttons (horizontal panels).
- Tooltips with the action and the window title.
- Middle click on maximize: vertically. Right click: horizontally.
- Option to hide the titlebar of maximized windows.
- Optional colored circle behind the buttons, for panels where the symbols are hard to see.
- English and Italian, following the system language.

## Requirements

- KDE Plasma 6. Tested on Plasma 6.8.2 (BigLinux) only.
- **The `org.kde.appletdecoration` library** from [applet-window-buttons6](https://github.com/moodyhunter/applet-window-buttons6). The widget does not work without it. On Arch based distributions it is in the `plasma-applet-window-buttons` package (tested with 0.14.0); elsewhere, build it from source. It is a compiled library: after a Plasma update it may need to be rebuilt.
- For the titlebar option and the middle and right click: the `plasma5support` module, `kreadconfig6`, `kwriteconfig6` and `dbus-send`.

## Install

Clone or download this repository, then from its folder:

```bash
kpackagetool6 -t Plasma/Applet -i .
```

To update an installed copy:

```bash
kpackagetool6 -t Plasma/Applet -u .
```

Restart the panel after an update:

```bash
systemctl --user restart plasma-plasmashell
```

Then add "Window Buttons" to a panel. The distribution package of the library ships its own widget (`org.kde.windowbuttons`) with a similar name: this one is `io.github.hanamichi27.windowbuttons`.

To remove it:

```bash
kpackagetool6 -t Plasma/Applet -r io.github.hanamichi27.windowbuttons
```

## Good to know

- Hiding the titlebar is a KWin setting: it stays on after the widget is removed, so turn it off first. Applications that draw their own titlebar are not affected.
- Maximizing in one direction only does not count as maximized: with "A maximized window is visible" the widget then hides.
- The window title is available in horizontal panels only.

## Translating

Translations are welcome. The widget comes in English and Italian.

1. Copy `po/template.pot` to `po/<language>.po`, where `<language>` is a code such as `de`, `fr` or `pt_BR`.
2. In the header, fill in `Language` and `Plural-Forms` (a program such as Poedit or Lokalize does it for you).
3. Translate the `msgstr` lines. Keep placeholders such as `%1` as they are. `po/it.po` can be used as an example.
4. Send the file through an [issue](https://github.com/Hanamichi27/kde-plasma6-window-buttons-applet/issues) or a pull request, together with the translation of the widget name, "Window Buttons", and of its description.

Nothing needs to be compiled to contribute. To try a translation on your own system, create the folder `contents/locale/<language>/LC_MESSAGES`, then compile and update the installed widget:

```bash
msgfmt -o contents/locale/<language>/LC_MESSAGES/plasma_applet_io.github.hanamichi27.windowbuttons.mo po/<language>.po
```

```bash
kpackagetool6 -t Plasma/Applet -u .
```

## Changes, credits, license

[Changelog](CHANGELOG.md) · [Credits](CREDITS.md) · GPL-2.0-or-later, see [LICENSE](LICENSE).
