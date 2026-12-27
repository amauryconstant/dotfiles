pragma ComponentBehavior: Bound

import "../"
import "../../"
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

// Waybar's tray module: icon-size 16, spacing 8.
//
// Right-click opens the item's own DBusMenu. QsMenuAnchor renders that
// natively, so the menu is the application's real menu rather than a
// reimplementation of it — the one popup strict parity actually requires.
BarWidget {
    id: root

    // Only the relevant icons are drawn: an app with something unread, or with
    // a window on screen. The rest sit behind one glyph, which shows them all
    // in place. On a narrow output Bar.qml sets `folded`, which hides the
    // merely on-screen ones too; unread ones always stay.
    property bool folded: false
    property bool expanded: false
    // qmllint disable missing-property
    readonly property var items: SystemTray.items.values
    // qmllint enable missing-property
    readonly property int total: root.items.length
    readonly property int unreadCount: root.items.filter(i => root.unread(i)).length
    readonly property int relevantCount: root.items.filter(i => root.unread(i) || root.onScreen(i)).length
    // Whether the collapsed tray hides anything, expanded or not.
    readonly property bool hasToggle: (root.folded ? root.unreadCount : root.relevantCount) < root.total
    // Widths for Bar.qml's fit, none of which depend on `folded` except the
    // expanded one.
    readonly property int unfoldedWidth: root.widthFor(root.relevantCount)
    readonly property int foldedWidth: root.widthFor(root.unreadCount)
    readonly property int expandedWidth: (root.total + (root.hasToggle ? 1 : 0)) * Config.chipSize

    function widthFor(shown: int): int {
        return (shown + (shown < root.total ? 1 : 0)) * Config.chipSize;
    }

    // "Slack_status_icon_1" is slack; the number is not stable.
    function appName(item: var): string {
        return String(item.id ?? "").toLowerCase().split("_")[0];
    }

    // Whole dot segments, so a `steam_app_123` game window is not Steam.
    function matches(key: string, name: string): bool {
        return key.toLowerCase().split(".").includes(name);
    }

    function unread(item: var): bool {
        const name = root.appName(item);
        if (Config.trayHidden.includes(name))
            return false;
        if (item.status === Status.NeedsAttention)
            return true;
        const tip = String(item.tooltipTitle ?? "");
        if (Config.trayTooltipRules[name]?.test(tip))
            return true;
        if (tip !== "" && Config.trayTooltipDecides.includes(name))
            return false;
        return Notifications.history.some(n => root.matches(Notifications.appKey(n), name));
    }

    // wayland.appId, never lastIpcObject: see WorkspacesWidget.
    function onScreen(item: var): bool {
        const name = root.appName(item);
        if (Config.trayHidden.includes(name))
            return false;
        // qmllint disable missing-property
        return Hyprland.toplevels.values.some(w => (w.workspace?.active ?? false) && root.matches(w.wayland?.appId ?? "", name));
        // qmllint enable missing-property
    }

    contentPad: 0
    contentSpacing: 0
    hoverBackground: false

    Item {
        height: Config.chipSize
        visible: root.hasToggle
        width: Config.chipSize

        Text {
            anchors.centerIn: parent
            color: root.restColor
            font.family: Config.guiFont
            font.pixelSize: Config.glyphBar
            text: Config.overflowGlyph
        }

        MouseArea {
            anchors.fill: parent

            onClicked: root.expanded = !root.expanded
        }
    }

    Repeater {
        // The whole model, filtered by `visible`: a filtered array would
        // rebuild every delegate on each change and close an open menu.
        model: SystemTray.items

        Item {
            id: entry

            required property var modelData
            // SystemTrayItem.menu is a DBusMenuHandle, which Quickshell does
            // not expose declaratively, so qmllint cannot resolve its type.
            // Suppressed inline, on this one line, rather than by adding
            // --unresolved-type to the tree-wide exemption list: that category
            // is also how a genuinely missing import shows up everywhere else.
            // qmllint disable unresolved-type
            readonly property var menuHandle: entry.modelData.menu
            // qmllint enable unresolved-type

            height: Config.chipSize
            visible: root.expanded || root.unread(entry.modelData) || (!root.folded && root.onScreen(entry.modelData))
            width: Config.chipSize

            IconImage {
                id: icon

                anchors.centerIn: parent
                implicitSize: Config.iconSize
                source: entry.modelData.icon
            }

            QsMenuAnchor {
                id: menu

                anchor.item: icon
                menu: entry.menuHandle
            }

            MouseArea {
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                anchors.fill: parent
                hoverEnabled: true

                // onlyMenu items have no activate action at all; showing their
                // menu on left click is what a tray host is expected to do.
                onClicked: event => {
                    if (event.button === Qt.MiddleButton) {
                        entry.modelData.secondaryActivate();
                        return;
                    }
                    if (event.button === Qt.RightButton || entry.modelData.onlyMenu) {
                        if (entry.modelData.hasMenu)
                            menu.open();
                        return;
                    }
                    entry.modelData.activate();
                }
                onWheel: event => entry.modelData.scroll(event.angleDelta.y, false)
            }
        }
    }
}
