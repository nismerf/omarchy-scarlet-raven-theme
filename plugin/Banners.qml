import QtQuick
import "Layout.js" as Layout

Item {
    id: scene
    property var lights: [0,0,0]
    property bool motion: true
    readonly property var tints: ["#d2b5ff", "#ffad62", "#7de7dc"]
    // Source bounds (140,760) to (1240,1840). The wallpaper carries all
    // three idle silks. Only a moving standard needs an overlay.
    width: 1100
    height: 1080
    Repeater {
        model: Layout.flags
        delegate: Item {
            id: standard
            required property int index
            required property var modelData
            property real lift: scene.lights[index] === 1 ? 1 : 0
            Behavior on lift {
                enabled: scene.motion
                NumberAnimation { duration: 810; easing.type: Easing.InOutSine }
            }
            property real cycle: 0
            visible: lift > 0 && patch.status === Image.Ready && texture.status === Image.Ready
            NumberAnimation on cycle {
                from: 0; to: 6.2831853; duration: 2850
                loops: Animation.Infinite
                running: scene.motion && standard.visible
            }
            // The patch is limited to the resting silhouette plus a small
            // antialias margin. It includes all fixed mast details.
            Image {
                id: patch
                source: standard.modelData[0] + "-patch.png"
                x: standard.modelData[7] - 140
                y: standard.modelData[8] - 760
                mipmap: true
            }
            Item {
                x: standard.modelData[1] - 140
                y: standard.modelData[2] - 760
                transform: Rotation { angle: standard.modelData[4] }
                Item {
                    x: -49
                    y: -890
                    width: 320
                    height: 900
                    opacity: standard.modelData[6]
                    transform: Scale {
                        origin.x: 49; origin.y: 890
                        xScale: standard.modelData[5]
                        yScale: (standard.modelData[2]-standard.modelData[3])/846
                    }
                    Image {
                        id: texture
                        source: standard.modelData[0] + ".png"
                        anchors.fill: parent
                        mipmap: true
                        visible: !wave.visible
                        transform: Scale {
                            origin.x: 66; origin.y: 60
                            xScale: 1 + standard.lift * (0.042 + (scene.motion ? .065*Math.sin(standard.cycle) : 0))
                        }
                    }
                    ShaderEffect {
                        id: wave
                        anchors.fill: parent
                        visible: GraphicsInfo.api !== GraphicsInfo.Software && status !== ShaderEffect.Error
                        property var cloth: texture
                        property real phase: standard.cycle - 1.14*standard.index
                        property real power: standard.lift
                        property real breeze: scene.motion ? 1 : 0
                        property color pigment: scene.tints[standard.index]
                        fragmentShader: "breeze.frag.qsb"
                    }
                }
            }
        }
    }
}
