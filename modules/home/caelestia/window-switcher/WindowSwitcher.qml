pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.services
import "../windowinfo" as WindowInfo

Scope {
    id: root

    property ShellScreen output
    property var offsets: ({})

    // A quick tap commits in Hyprland before any capture streams are created.
    property bool revealed: false
    onOutputChanged: {
        revealed = false;
        if (output) reveal.restart();
        else reveal.stop();
    }
    Timer {
        id: reveal
        interval: 70
        onTriggered: root.revealed = !!root.output
    }

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name !== "custom" || !event.data.startsWith("caelestia-switcher "))
                return;
            const fields = event.data.split(" ");
            const screen = Quickshell.screens.find(s => s.name === fields[1]);
            if (fields[1] === "close" || !screen) {
                root.output = null;
                root.offsets = {};
                return;
            }
            const offsets = {};
            for (const slot of fields.slice(2)) {
                const [offset, address] = slot.split(":");
                offsets[address] = Number(offset);
            }
            root.offsets = offsets;
            root.output = screen;
        }
    }

    Loader {
        active: root.revealed && !!root.output
        sourceComponent: PanelWindow {
            id: overlay
            screen: root.output
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "caelestia-window-switcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: Qt.rgba(0, 0, 0, 0.15)
            mask: Region {}

            readonly property real cardWidth: Math.min(width * 0.46, height * 0.83, 650)

            Repeater {
                model: Hypr.toplevels
                delegate: Loader {
                    id: slot
                    required property HyprlandToplevel modelData
                    readonly property var offset: root.offsets[modelData.lastIpcObject.address]
                    readonly property int distance: Math.abs(offset ?? 3)
                    active: offset !== undefined
                    visible: active
                    width: overlay.cardWidth
                    height: width * 0.66
                    x: (overlay.width - width) / 2 + (offset ?? 0) * width * 0.64
                    y: (overlay.height - height) / 2 + distance * height * 0.055
                    z: 3 - distance
                    scale: distance === 0 ? 1 : distance === 1 ? 0.74 : 0.55
                    opacity: distance === 0 ? 1 : distance === 1 ? 0.92 : 0.72
                    Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    sourceComponent: Rectangle {
                        radius: 12
                        color: Colours.palette.m3surfaceContainerHigh
                        border.width: slot.distance === 0 ? 2 : 0
                        border.color: Colours.palette.m3primary

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 4

                            RowLayout {
                                id: heading
                                Layout.fillWidth: true
                                readonly property string appId: slot.modelData.lastIpcObject.class ?? ""
                                readonly property var entry: DesktopEntries.heuristicLookup(appId)
                                MaterialIcon {
                                    visible: !heading.entry?.icon
                                    text: "apps"
                                    color: Colours.palette.m3onSurfaceVariant
                                }
                                IconImage {
                                    visible: !!heading.entry?.icon
                                    implicitSize: 24
                                    source: visible ? Quickshell.iconPath(heading.entry.icon, "application-x-executable") : ""
                                }
                                StyledText {
                                    Layout.fillWidth: true
                                    text: heading.entry?.name || heading.appId
                                    color: Colours.palette.m3onSurface
                                    elide: Text.ElideRight
                                }
                            }

                            WindowInfo.Preview {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumWidth: 0
                                clip: true
                                screen: overlay.screen
                                client: slot.modelData
                            }
                        }
                    }
                }
            }
        }
    }
}
