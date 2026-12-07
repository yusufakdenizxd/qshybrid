import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"

PanelWindow {
    id: root

    property bool open: false
    property string title: "Select"
    property string searchPlaceholder: "Search..."
    property var items: [] // [{ label: string, value: var }]
    property var activeValue: null
    property string emptyText: "No matches"
    default property alias headerExtra: extraSlot.data

    signal selected(var value)
    signal previewed(var value)
    signal previewEnded()
    signal closed()

    property var _hoveredValue: null
    property bool _previewActive: false

    readonly property var filteredItems: {
        const q = searchInput.text.trim().toLowerCase()
        if (!q) return items
        return items.filter(it => it.label.toLowerCase().indexOf(q) !== -1)
    }

    visible: open
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"

    onOpenChanged: {
        if (open) {
            searchInput.text = ""
            listView.currentIndex = -1
            Qt.callLater(() => searchInput.forceActiveFocus())
        } else {
            previewTimer.stop()
            if (_previewActive) {
                _previewActive = false
                previewEnded()
            }
        }
    }

    Timer {
        id: previewTimer
        interval: 400
        repeat: false
        onTriggered: {
            if (root.open && root._hoveredValue !== null) {
                root._previewActive = true
                root.previewed(root._hoveredValue)
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.closed()
    }

    Rectangle {
        anchors.centerIn: parent
        width: 420
        height: Math.min(420, contentCol.implicitHeight + Tokens.gap * 4)
        color: Tokens.surface
        border.color: Tokens.border
        radius: Tokens.radius * 2

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: Tokens.gap * 2
            }
            spacing: Tokens.gap

            Text {
                text: root.title
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize + 1
                font.bold: true
            }

            ColumnLayout {
                id: extraSlot
                Layout.fillWidth: true
                spacing: Tokens.gap
                visible: children.length > 0
            }

            TextField {
                id: searchInput
                Layout.fillWidth: true
                placeholderText: root.searchPlaceholder
                placeholderTextColor: Tokens.fgMuted
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
                background: Rectangle {
                    color: Tokens.surfaceAlt
                    border.color: searchInput.activeFocus ? Tokens.accent : Tokens.border
                    radius: Tokens.radius
                }
                onTextChanged: {
                    if (!root.open) return
                    const q = text.trim()
                    if (q.length > 0 && root.filteredItems.length > 0) {
                        listView.currentIndex = 0
                        root._hoveredValue = root.filteredItems[0].value
                        previewTimer.restart()
                    } else {
                        previewTimer.stop()
                        listView.currentIndex = -1
                        root._hoveredValue = null
                        if (root._previewActive) {
                            root._previewActive = false
                            root.previewEnded()
                        }
                    }
                }
                Keys.onEscapePressed: root.closed()
                Keys.onDownPressed: {
                    if (root.filteredItems.length === 0) return
                    listView.currentIndex = Math.min(root.filteredItems.length - 1, listView.currentIndex + 1)
                    listView.positionViewAtIndex(listView.currentIndex, ListView.Contain)
                    root._hoveredValue = root.filteredItems[listView.currentIndex].value
                    previewTimer.restart()
                }
                Keys.onUpPressed: {
                    if (root.filteredItems.length === 0) return
                    listView.currentIndex = Math.max(0, listView.currentIndex - 1)
                    listView.positionViewAtIndex(listView.currentIndex, ListView.Contain)
                    root._hoveredValue = root.filteredItems[listView.currentIndex].value
                    previewTimer.restart()
                }
                Keys.onReturnPressed: {
                    if (listView.currentIndex >= 0 && listView.currentIndex < root.filteredItems.length) {
                        previewTimer.stop()
                        root._previewActive = false
                        root._hoveredValue = null
                        root.selected(root.filteredItems[listView.currentIndex].value)
                        root.closed()
                    }
                }
            }

            Text {
                visible: root.filteredItems.length === 0
                text: root.emptyText
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            ListView {
                id: listView
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(260, contentHeight)
                clip: true
                spacing: 4
                model: root.filteredItems

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    property bool selected: modelData.value === root.activeValue
                    property bool previewed: root._previewActive && root._hoveredValue === modelData.value && !selected
                    property bool hovered: (itemMouse.containsMouse || listView.currentIndex === index) && !selected

                    width: ListView.view.width
                    height: Tokens.touchTarget
                    color: selected ? Tokens.accent : Tokens.surfaceAlt
                    border.color: previewed ? Tokens.accent : (hovered ? Tokens.border : "transparent")
                    border.width: previewed ? 2 : (hovered ? 1 : 0)
                    radius: Tokens.radius

                    Text {
                        anchors {
                            fill: parent
                            leftMargin: Tokens.gap * 2
                            rightMargin: Tokens.gap * 2
                        }
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideMiddle
                        text: modelData.label
                        color: selected ? Tokens.bg : Tokens.fg
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize
                        font.bold: selected
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            root._hoveredValue = modelData.value
                            previewTimer.restart()
                        }
                        onExited: {
                            if (root._hoveredValue !== modelData.value) return
                            previewTimer.stop()
                            root._hoveredValue = null
                            if (root._previewActive) {
                                root._previewActive = false
                                root.previewEnded()
                            }
                        }
                        onClicked: {
                            previewTimer.stop()
                            root._previewActive = false
                            root._hoveredValue = null
                            root.selected(modelData.value)
                            root.closed()
                        }
                    }
                }
            }
        }
    }
}
