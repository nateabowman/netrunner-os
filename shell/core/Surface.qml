import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.core
PanelWindow {
    id: root
    function screenshot(path) { frame.grabToImage(result=>result.saveToFile(path)) }
    property string panelName: ""
    property string title: ""
    property real preferredWidth: 760
    property real preferredHeight: 720
    default property alias contents: content.data
    readonly property bool shown: Shell.open===panelName && !Shell.locked
    screen: Shell.panelScreen
    anchors { top:true;bottom:true;left:true;right:true }
    exclusionMode: ExclusionMode.Ignore
    color:"transparent"
    visible: life.retained
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace:"netrunner-panel"
    WlrLayershell.keyboardFocus:life.interactive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    PanelLifecycle { id:life;requested:root.shown }
    Rectangle { anchors.fill:parent;color:"#990a0a10";opacity:life.progress;enabled:life.interactive;TapHandler { onTapped:Shell.close() } }
    Rectangle {
        id:frame
        x: Math.max(8,Math.min(80,(root.width-width)/2))
        anchors.verticalCenter:parent.verticalCenter
        width:Math.min(root.preferredWidth*Theme.textScale,root.width-16)
        height:Math.min(root.preferredHeight*Theme.textScale,root.height-64)
        color:Theme.surface;border.color:Theme.line
        opacity:life.progress;enabled:life.interactive
        transform:Translate { x:Theme.fullMotion ? -16*(1-life.progress):0 }
        TapHandler {}
        Rectangle { width:3;height:parent.height;color:Theme.teal }
        Text { id:heading;x:24;y:18;width:parent.width-140;elide:Text.ElideRight;text:root.title;color:Theme.white;font.family:Theme.label;font.pixelSize:26*Theme.textScale;font.weight:Font.Bold }
        Button { anchors {right:parent.right;top:parent.top;margins:12}
text:"Close";onClicked:Shell.close() }
        Item { id:content;anchors {left:parent.left;right:parent.right;top:heading.bottom;bottom:parent.bottom;leftMargin:24;rightMargin:24;topMargin:16;bottomMargin:20} }
    }
}
