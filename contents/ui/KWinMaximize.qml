/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

// Maximizes the active window in one direction only. The task manager has no
// request for it, so the KWin shortcut is invoked.
Item {
    function invoke(vertical) {
        executable.connectSource("dbus-send --session --type=method_call --dest=org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut string:'Window Maximize "
            + (vertical ? "Vertical" : "Horizontal") + "'");
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"

        onNewData: (source, data) => {
            disconnectSource(source);

            if (data["exit code"] !== 0)
                console.warn("window buttons:", source, data["stderr"]);
        }
    }
}
