import QtQuick
import qs.core
Item {
    implicitWidth: 24; implicitHeight: 24
    Canvas {
        id:canvas
        anchors.fill: parent
        onPaint: { var c=getContext("2d"); c.reset(); c.strokeStyle=Theme.teal; c.lineWidth=2; c.beginPath(); c.moveTo(width*.15,height*.8); c.lineTo(width*.15,height*.2); c.lineTo(width*.85,height*.8); c.lineTo(width*.85,height*.2); c.stroke() }
        Connections { target: Theme; function onTealChanged() { canvas.requestPaint() } }
    }
}
