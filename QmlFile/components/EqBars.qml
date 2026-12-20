import QtQuick
import ariaplayer

// 三根跳动的均衡器竖条（正在播放指示）
Item
{
    id: root
    property color color: Theme.red
    property bool running: true
    property real barWidth: 2.5
    property real spacing: 2
    property real maxHeight: 12
    property var levels: [0.36, 0.95, 0.62]

    width: 3 * barWidth + 2 * spacing
    height: maxHeight

    Row
    {
        anchors.bottom: parent.bottom
        spacing: root.spacing

        Repeater
        {
            model: 3
            Rectangle
            {
                id: bar
                width: root.barWidth
                height: root.maxHeight * root.levels[index]
                radius: root.barWidth / 2
                color: root.color
                transformOrigin: Item.Bottom

                SequentialAnimation
                {
                    running: root.running
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 150 }
                    NumberAnimation { target: bar; property: "scale"; from: 1.0; to: 0.4; duration: 450; easing.type: Easing.InOutSine }
                    NumberAnimation { target: bar; property: "scale"; from: 0.4; to: 1.0; duration: 450; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
