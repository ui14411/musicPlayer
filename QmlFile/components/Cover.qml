import QtQuick
import Qt5Compat.GraphicalEffects
import ariaplayer

// 封面图：圆角裁切 + 加载失败/空路径时显示灰底 + 音符占位
Item
{
    id: root
    property string source: ""
    property real radius: 0
    property bool circle: false

    readonly property real effRadius: circle ? Math.min(width, height) / 2 : radius
    readonly property real iconSize: Math.min(width, height) * 0.38

    Rectangle
    {
        anchors.fill: parent
        radius: root.effRadius
        color: "#E9EDF6"
    }

    Icon
    {
        anchors.centerIn: parent
        visible: img.status !== Image.Ready
        name: "music"
        size: root.iconSize
        color: "#A4ABBC"
    }

    Image
    {
        id: img
        anchors.fill: parent
        source: Theme.cover(root.source)
        fillMode: Image.PreserveAspectCrop
        smooth: true
        visible: status === Image.Ready
        layer.enabled: true
        layer.effect: OpacityMask
        {
            maskSource: Rectangle
            {
                width: img.width
                height: img.height
                radius: root.effRadius
                color: "white"
            }
        }
    }
}
