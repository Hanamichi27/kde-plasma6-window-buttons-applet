/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

// Reads and writes KWin's BorderlessMaximizedWindows option with the KDE command
// line tools, because the decoration library does not offer it in every build.
Item {
    id: kwin

    signal loaded(bool enabled)
    // the option was off and has just been turned on
    signal turnedOn()

    readonly property string readCommand: "kreadconfig6 --file kwinrc --group Windows --key BorderlessMaximizedWindows --default false"

    function read() {
        executable.connectSource(readCommand);
    }

    function write(enabled) {
        // the previous value is printed first
        executable.connectSource(readCommand + " && kwriteconfig6 --file kwinrc --group Windows --key BorderlessMaximizedWindows --type bool " + (enabled ? "true" : "false")
            + " && dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure");
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"

        onNewData: (source, data) => {
            disconnectSource(source);

            if (data["exit code"] !== 0)
                console.warn("window buttons:", source, data["stderr"]);
            else if (source === kwin.readCommand)
                kwin.loaded(data["stdout"].trim() === "true");
            else if (source.endsWith("reconfigure") && source.indexOf("--type bool true") !== -1 && data["stdout"].trim() !== "true")
                kwin.turnedOn();
        }
    }
}
