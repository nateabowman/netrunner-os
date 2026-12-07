import QtQuick
import qs.core

FocusScope {
    id: root
    property string text: ""
    property string label: text
    property bool checked: false
    property bool destructive: false
    signal clicked()
    activeFocusOnTab: true
    implicitWidth: caption.implicitWidth + 24
    implicitHeight: Theme.controlHeight
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: if (enabled) clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (enabled) clicked()
            event.accepted = true
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: Theme.stealth ? 5 : 2
        color: root.checked || hover.hovered ? Theme.interactionFill : Theme.surfaceRaised
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.focusRing : root.destructive ? Theme.error : Theme.border
        opacity: root.enabled ? 1 : 0.45
        Behavior on color { ColorAnimation { duration: Theme.feedbackDuration } }
    }
    Text {
        id: caption
        anchors.centerIn: parent
        text: root.text
        color: root.destructive ? Theme.error : Theme.textPrimary
        font.family: Theme.plainFont
        font.pixelSize: Theme.bodySize
        textFormat: Text.PlainText
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: { root.forceActiveFocus(); root.clicked() } }
}
