pragma ComponentBehavior: Bound
import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property var player: null
    IpcHandler {
        target: "scarletRaven"
        function hide(): void { Qt.quit() }
        function status(): string {
            return root.player ? JSON.stringify({
                position: root.player.position, duration: root.player.duration,
                playing: root.player.playing, error: root.player.errorString
            }) : "starting"
        }
    }

    // The desktop owns the idle and lock timers. Release the layer on lock or theme change.
    // Also catch activity swallowed by compositor bindings, such as media keys.
    IdleMonitor {
        timeout: 2
        respectInhibitors: false
        property bool ready: false
        onIsIdleChanged: {
            if (isIdle) ready = true
            else if (ready) Qt.quit()
        }
    }
    FileView {
        path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.name"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: if (text().trim() !== "scarlet-raven") Qt.quit()
    }
    Process {
        id: lockCheck
        command: ["timeout", "2", "omarchy-shell", "lock", "isLocked"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "false") Qt.quit()
        }
        onExited: function(code, status) { if (code !== 0) Qt.quit() }
    }
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: if (!lockCheck.running) lockCheck.running = true
    }

    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {
            required property var modelData
            screen: modelData
            anchors { left: true; right: true; top: true; bottom: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#100f0e"
            WlrLayershell.namespace: "scarlet-raven-flight"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MediaPlayer {
                id: movie
                source: Qt.resolvedUrl("raven.mp4")
                videoOutput: surface
                loops: MediaPlayer.Infinite
                Component.onCompleted: {
                    root.player = movie
                    play()
                }
                onErrorOccurred: function(error, errorString) {
                    console.error("Scarlet Raven", errorString)
                    Qt.quit()
                }
            }
            VideoOutput {
                id: surface
                anchors.fill: parent
                fillMode: VideoOutput.PreserveAspectCrop
                focus: true
                Keys.onPressed: function(event) { event.accepted = true; Qt.quit() }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    hoverEnabled: true
                    cursorShape: Qt.BlankCursor
                    property real startX: -1
                    property real startY: -1
                    property bool armed: false
                    Timer { interval: 350; running: true; onTriggered: parent.armed = true }
                    onPositionChanged: function(mouse) {
                        if (!armed || startX < 0) {
                            startX = mouse.x
                            startY = mouse.y
                        } else if (Math.abs(mouse.x-startX) + Math.abs(mouse.y-startY) > 3) {
                            Qt.quit()
                        }
                    }
                    onPressed: Qt.quit()
                    onWheel: Qt.quit()
                }
            }
        }
    }
}
