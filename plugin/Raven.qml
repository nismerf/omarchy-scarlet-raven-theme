import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons
import "Arrival.js" as Arrival

Item {
    id: root
    property var shell: null
    readonly property string dir: Quickshell.env("HOME") + "/.local/state/omarchy/current/"
    readonly property string still: dir + "theme/backgrounds/1-scarlet-raven.png"
    readonly property var names: ["imp","anvil","veritas"]
    property var states: [-1,-1,-1]
    property bool selected: false
    readonly property bool activeTheme: selected && !(shell && shell.sessionLocked)
    property int generation: 0
    property int settled: 0
    readonly property bool showBanners: activeTheme && settled === 3

    function reset() {
        generation++
        settled = 0
        states = [-1,-1,-1]
    }
    onActiveThemeChanged: reset()
    FileView {
        path: root.dir + "theme.name"
        watchChanges: true
        onFileChanged: { root.selected = false; reload() }
        onLoaded: root.selected = text().trim() === "scarlet-raven"
        onLoadFailed: root.selected = false
    }
    FileView {
        path: root.dir + "theme.generation"
        watchChanges: true
        onFileChanged: { root.reset(); reload() }
    }

    // Sample quickly during transitions, slowly on a stable desktop.
    // A losing process can never release a newer activation.
    Process {
        id: check
        property int started: -1
        command: ["timeout","2","bash","-c","omarchy-shell shell themeIntroBusy && omarchy-shell shell selectedBackground && owe status && owe render-status"]
        stdout: StdioCollector {
            onStreamFinished: root.settled = Arrival.next(root.settled,root.generation,check.started,
                                                         root.activeTheme,Arrival.matches(text,root.still))
        }
        onExited: function(code, status) {
            if (code !== 0 && started === root.generation) root.settled = 0
        }
    }
    Timer {
        running: root.activeTheme
        interval: root.showBanners ? 3000 : 120
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!check.running) {
            check.started = root.generation
            check.running = true
        }
    }
    Repeater {
        model: root.names
        delegate: Item {
            id: probe
            required property string modelData
            required property int index
            function setStatus(value) {
                if (root.states[index] === value) return
                const next = root.states.slice()
                next[index] = value
                root.states = next
            }
            // Jobs share the lock. Only an exclusive probe can see them all finish.
            readonly property string runtime: Quickshell.env("XDG_RUNTIME_DIR") || ""
            Process {
                id: request
                property int started: -1
                command: ["flock", "-n", "-E", "77", "--",
                          probe.runtime + "/scarlet-raven-" + probe.modelData + ".lock", "/usr/bin/true"]
                onExited: function(code, status) {
                    if (started === root.generation && root.showBanners)
                        probe.setStatus(code === 77 ? 1 : (code === 0 ? 0 : -1))
                }
            }
            Timer {
                interval: 1200
                repeat: true
                triggeredOnStart: true
                running: root.showBanners && probe.runtime.length > 0
                onTriggered: if (!request.running) {
                    request.started = root.generation
                    request.running = true
                }
            }
        }
    }
    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property real fit: Math.max(modelData.width / 2880, modelData.height / 1920)
            readonly property real left: (modelData.width - 2880 * fit) / 2 + 140 * fit
            readonly property real topEdge: (modelData.height - 1920 * fit) / 2 + 760 * fit
            anchors { top: true; left: true }
            margins.left: Math.max(0, Math.floor(left))
            margins.top: Math.max(0, Math.floor(topEdge))
            implicitWidth: Math.max(1, Math.min(modelData.width - margins.left, Math.ceil(1100 * fit + 1)))
            implicitHeight: Math.max(1, Math.min(modelData.height - margins.top, Math.ceil(1080 * fit + 1)))
            visible: root.showBanners && left < modelData.width && left + 1100 * fit > 0
            color: "transparent"
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "scarlet-raven-nobori"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            Banners {
                x: win.left - win.margins.left
                y: win.topEdge - win.margins.top
                scale: win.fit
                transformOrigin: Item.TopLeft
                motion: Commons.Style.duration(180) > 0
                lights: win.visible ? root.states : [0,0,0]
            }
        }
    }
}
