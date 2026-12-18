import QtQuick
import qs.colors

Canvas {
    id: icon
    property color iconColor: Colors.foreground
    property real strokeWidth: 1.25
    onIconColorChanged: requestPaint()
    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.scale(width / 16, height / 18);
        ctx.strokeStyle = iconColor;
        ctx.lineWidth = strokeWidth;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";
        ctx.beginPath();
        ctx.moveTo(8, 1); ctx.lineTo(8, 17); ctx.lineTo(13, 13); ctx.lineTo(3, 5);
        ctx.moveTo(3, 13); ctx.lineTo(13, 5); ctx.lineTo(8, 1);
        ctx.stroke();
    }
}
