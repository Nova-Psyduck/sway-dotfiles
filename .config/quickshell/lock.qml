import QtQuick
import Quickshell
import Quickshell.Wayland

// Standalone lockscreen entry point.
// Launch directly with:
//   quickshell -p ~/.config/quickshell/lock.qml
ShellRoot {
    id: root

    LockContext {
        id: lockContext
        onUnlocked: {
            lockContext.stopPam();
            sessionLock.locked = false;
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: true

        onLockStateChanged: {
            if (!locked)
                Qt.quit();
        }

        LockSurface {
            sessionLock: sessionLock
            context: lockContext
        }
    }

    Component.onCompleted: lockContext.startPam()
}
