import QtQuick
import Qt5Compat.GraphicalEffects
import ariaplayer

// SVG 图标（icons/*.svg，黑色绘制）+ ColorOverlay 染色
Item
{
    id: root
    property string name: ""
    property color color: "#5F6678"
    property real size: 18

    width: size
    height: size

    Image
    {
        anchors.fill: parent
        source: root.name.length > 0 ? Theme.iconUrl(root.name) : ""
        sourceSize: Qt.size(Math.ceil(root.size * 2), Math.ceil(root.size * 2))
        fillMode: Image.PreserveAspectFit
        smooth: true
        layer.enabled: true
        layer.effect: ColorOverlay
        {
            color: root.color
        }
    }
}
