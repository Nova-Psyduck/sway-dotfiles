import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import "bar"

// Main Quickshell daemon entry point.
// Run `quickshell` in your SwayFX config, then trigger locking via:
//   quickshell ipc call lock lock
ShellRoot {
    id: root

    property bool powerSoundReady: false
    property bool lastOnBattery: true

    Process {
        id: powerSoundProc
    }

    Timer {
        id: powerSoundReadyTimer
        interval: 1500
        running: true
        repeat: false
        onTriggered: {
            root.lastOnBattery = UPower.onBattery;
            root.powerSoundReady = true;
        }
    }

    Connections {
        target: UPower
        function onOnBatteryChanged() {
            const onBat = UPower.onBattery;
            if (!root.powerSoundReady) {
                root.lastOnBattery = onBat;
                return;
            }
            if (root.lastOnBattery && !onBat) {
                powerSoundProc.running = false;
                powerSoundProc.command = ["pw-play", "--media-role", "Notification", "/usr/share/sounds/freedesktop/stereo/power-plug.oga"];
                powerSoundProc.running = true;
            } else if (!root.lastOnBattery && onBat) {
                powerSoundProc.running = false;
                powerSoundProc.command = ["pw-play", "--media-role", "Notification", "/usr/share/sounds/freedesktop/stereo/power-unplug.oga"];
                powerSoundProc.running = true;
            }
            root.lastOnBattery = onBat;
        }
    }

    LockContext {
        id: lockContext
        onUnlocked: {
            lockContext.stopPam();
            sessionLock.locked = false;
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: false

        LockSurface {
            sessionLock: sessionLock
            context: lockContext
        }
    }

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    IpcHandler {
        target: "lock"

        function lock() {
            if (!sessionLock.locked) {
                lockContext.startPam();
                sessionLock.locked = true;
            }
        }

        function unlock() {
            if (sessionLock.locked) {
                lockContext.unlocked();
                lockContext.stopPam();
            }
        }
    }
}
