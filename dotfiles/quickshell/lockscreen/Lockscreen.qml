import Quickshell
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../config"

ShellRoot {
    id: root

    LockContext {
        id: lockContext
    }

    Timer {
        id: resetTimer
        interval: 1000
        repeat: false
        onTriggered: {
            invert = false;
            if (lockContext.message === "Touch the fingerprint sensor") {
                displayText = "SCAN 󰈷 FINGERPRINT";
            } else if (lockContext.message === "Looking for you...") {
                displayText = "SCAN  FACE";
            } else if (lockContext.message === "Password: ") {
                displayText = "";
            } else {
                lockContext.restart();
                displayText = "SYSTEM LOCKED";
            }
        }
    }
    property bool invert: false
    property string displayText: "SYSTEM LOCKED"

    Connections {
        target: lockContext

        function onMessageChanged() {
            switch (lockContext.message) {
            case "Touch the fingerprint sensor":
                displayText = "SCAN 󰈷 FINGERPRINT";
                break;
            case "Looking for you...":
                displayText = "SCAN  FACE";
                break;
            case "Failed to authenticate.":
                invert = true;
                resetTimer.restart();
                displayText = "ACCESS DENIED";
                break;
            case "Password: ":
                if (!resetTimer.running) {
                    invert = false;
                    displayText = "";
                }
                break;
            default:
                if (resetTimer.running && !lockContext.responseRequired) {
                    displayText = "ACCESS DENIED";
                }
            }
        }
        function onFailure() {
            displayText = "ACCESS DENIED";
            resetTimer.restart();
        }
    }
    property bool shouldShowLockscreen: false
    property bool shouldShowUnlockscreen: false

    // put the real session lock up. The intro (if showing) stays up until the
    // compositor confirms the lock surface covers every output, so the desktop
    // never flashes between the two.
    function lockNow() {
        console.info("lockscreen: locking");
        sessionLock.locked = true;
        resetCountdown();
        if (shouldShowLockscreen)
            introHideFallback.restart();
    }
    function unlockNow() {
        console.info("lockscreen: unlocking");
        suspendTimer.stop();
        countdown.stop();
        lockContext.abort();
        sessionLock.locked = false;
    }
    // in case `secure` never flips (e.g. already secure), don't leave the intro up
    Timer {
        id: introHideFallback
        interval: 1000
        onTriggered: root.shouldShowLockscreen = false
    }
    // (re)start PAM so fingerprint/face/password prompts are live
    function startAuth() {
        resetTimer.stop();
        invert = false;
        displayText = "SYSTEM LOCKED";
        lockContext.restart();
    }
    function resetCountdown() {
        suspendTimer.restart();
        countdown.restart();
    }

    IpcHandler {
        target: "lockscreen"
        // manual lock (loginctl lock-session / wlogout): intro animation, then lock + PAM
        function lock() {
            if (!sessionLock.locked)
                root.shouldShowLockscreen = true;
        }
        // hypridle timeout: same as a manual lock (intro -> lock -> PAM);
        // the lock screen's countdown handles suspending
        function idle() {
            lock();
        }
        // before sleep: make sure we're locked, and stop PAM so face auth
        // isn't holding the camera across suspend
        function presleep() {
            lockContext.abort();
            if (!sessionLock.locked)
                root.lockNow();
        }
        // after wake: start PAM and give a fresh countdown
        function postsleep() {
            if (sessionLock.locked) {
                root.startAuth();
                root.resetCountdown();
            }
        }
    }

    property int timer: 0
    property int timeout: 60
    NumberAnimation {
        id: countdown
        from: timeout
        to: 0
        duration: timeout * 1000
        target: root
        property: "timer"
    }
    // suspend after `timeout` seconds of inactivity on the lock screen
    Timer {
        id: suspendTimer
        interval: timeout * 1000
        repeat: true
        onTriggered: {
            if (!sessionLock.locked) {
                console.warn("lockscreen: suspend timer fired while unlocked, ignoring");
                stop();
                countdown.stop();
                return;
            }
            countdown.restart();
            suspend.startDetached();
        }
    }

    Connections {
        target: Lockevents
        function onCancelCompleted() {
            root.shouldShowLockscreen = false;
        }
        function onIntroCompleted() {
            root.lockNow();
            root.startAuth();
        }
        function onResetTimer() {
            if (sessionLock.locked)
                root.resetCountdown();
        }
        function onUnlocked() {
            root.shouldShowUnlockscreen = true;
        }
        function onUnlockScreenUp() {
            root.unlockNow();
        }
    }
    readonly property var suspend: Process {
        command: ["systemctl", "suspend"]
    }

    Variants {
        model: Quickshell.screens
        delegate: Item {
            required property var modelData

            LazyLoader {
                active: shouldShowLockscreen
                IntroLockscreen {
                    screen: modelData
                }
            }
            LazyLoader {
                active: shouldShowUnlockscreen
                Unlockscreen {
                    screen: modelData
                    onUnlocked: shouldShowUnlockscreen = false
                }
            }
        }
    }
    WlSessionLock {
        id: sessionLock
        locked: false

        onSecureStateChanged: {
            console.info("lockscreen: secure =", secure);
            if (secure) {
                introHideFallback.stop();
                root.shouldShowLockscreen = false;
            } else {
                Lockevents.lockReleased();
            }
        }

        surface: WlSessionLockSurface {
            color: Theme.bgBase
            Loader {
                active: parent.width > 0 && parent.height > 0
                anchors.fill: parent
                sourceComponent: LockSurface {
                    id: lockSurface
                    anchors.fill: parent
                    context: lockContext
                    invert: root.invert
                    displayText: root.displayText
                    timer: root.timer
                    resetTimerRunning: resetTimer.running
                }
            }
        }
    }
}
