import QtQuick
import ariaplayer

// 轻量滑条：value 由调用方绑定；拖动用 moved(v) 通知，不直接写 value
Item
{
    id: root
    property real from: 0
    property real to: 1
    property real value: 0
    property real stepSize: 0
    property color accent: Theme.red
    property color trackColor: "#E4E8F2"
    property bool centerMark: false

    readonly property bool dragging: mouse.pressed
    readonly property real frac: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0

    signal moved(real v)

    implicitWidth: 120
    implicitHeight: 20
    height: 20

    Rectangle
    {
        id: track
        x: 0
        y: (root.height - 4) / 2
        width: root.width
        height: 4
        radius: 2
        color: root.trackColor
    }

    Rectangle
    {
        visible: !root.centerMark
        x: 0
        y: track.y
        width: track.width * root.frac
        height: 4
        radius: 2
        color: root.accent
    }

    // 0 刻度线（歌词偏移用）
    Rectangle
    {
        visible: root.centerMark
        x: track.width / 2 - 0.75
        y: track.y - 3
        width: 1.5
        height: 10
        radius: 1
        color: "#C3CAD9"
    }

    Rectangle
    {
        x: Math.max(-width / 2, Math.min(track.width - width / 2, track.width * root.frac - width / 2))
        y: root.height / 2 - height / 2
        width: 18
        height: 18
        radius: 9
        color: root.accent
        opacity: 0.16
    }

    Rectangle
    {
        x: Math.max(-width / 2, Math.min(track.width - width / 2, track.width * root.frac - width / 2))
        y: root.height / 2 - height / 2
        width: 12
        height: 12
        radius: 6
        color: "#FFFFFF"
        border.color: root.accent
        border.width: 1.5
    }

    MouseArea
    {
        id: mouse
        x: 0
        y: -10
        width: root.width
        height: root.height + 20
        preventStealing: true

        onPressed: (e) => root.applyX(e.x)
        onPositionChanged: (e) => { if (pressed) root.applyX(e.x) }
    }

    function applyX(mx)
    {
        var f = Math.max(0, Math.min(1, mx / Math.max(1, width)))
        var v = from + f * (to - from)
        if (stepSize > 0)
            v = Math.round(v / stepSize) * stepSize
        v = Math.max(from, Math.min(to, v))
        moved(v)
    }
}
