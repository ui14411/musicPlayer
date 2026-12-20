import QtQuick
import Qt5Compat.GraphicalEffects
import ariaplayer

// 双耳页单侧卡片：L / R 两种配色由 accent 传入
Item
{
    id: card

    property string ghostChar: "L"
    property string badgeText: "L / 左耳"
    property color accent: Theme.red
    property color accentSoft: "#1FF05A5A"
    property string name: ""
    property string cover: ""
    property real pos: 0
    property real dur: 1
    property bool playing: false
    property real volume: 1
    property var lrc: []
    property int activeIdx: -1

    signal toggled()
    signal sought(real v)
    signal volumeMoved(real v)

    onActiveIdxChanged:
    {
        if (activeIdx >= 0)
            lrcList.positionViewAtIndex(activeIdx, ListView.Center)
    }

    onAccentChanged: ringCanvas.requestPaint()

    DropShadow
    {
        anchors.fill: bgRect
        source: bgRect
        radius: 24
        samples: 25
        color: "#1A606E96"
        verticalOffset: 10
        cached: true
    }

    Rectangle
    {
        id: bgRect
        anchors.fill: parent
        radius: 28
        color: Theme.panel
        border.color: "#FFFFFF"
        border.width: 1
    }

    // 巨大的 L / R 水印
    Text
    {
        anchors.right: parent.right
        anchors.rightMargin: 18
        y: -14
        text: card.ghostChar
        font.family: Theme.latinFont
        font.pixelSize: 150
        font.bold: true
        color: "#0A2A2E3A"
    }

    // ================= 左列：唱片 + 进度 + 控制 =================
    Item
    {
        id: leftCol
        width: 184
        anchors.left: parent.left
        anchors.leftMargin: 22
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Column
        {
            anchors.centerIn: parent
            width: parent.width
            spacing: 0

            // 唱片（环形刻度 + 旋转封面）
            Item
            {
                width: parent.width
                height: 156

                Item
                {
                    id: discBox
                    width: 156
                    height: 156
                    anchors.horizontalCenter: parent.horizontalCenter

                Canvas
                {
                    id: ringCanvas
                    anchors.fill: parent
                    onPaint:
                    {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        var c = width / 2
                        var s = width / 172.0

                        ctx.lineWidth = 1
                        ctx.strokeStyle = "#E3E7F1"
                        ctx.beginPath()
                        ctx.arc(c, c, 84 * s, 0, Math.PI * 2)
                        ctx.stroke()

                        ctx.globalAlpha = 0.35
                        ctx.strokeStyle = card.accent
                        ctx.lineWidth = 9 * s
                        ctx.setLineDash([1.4 * s, 4.6 * s])
                        ctx.beginPath()
                        ctx.arc(c, c, (84 - 6) * s, 0, Math.PI * 2)
                        ctx.stroke()
                        ctx.setLineDash([])
                        ctx.globalAlpha = 1
                    }
                    onWidthChanged: requestPaint()
                }

                Rectangle
                {
                    anchors.centerIn: parent
                    width: 114
                    height: 114
                    radius: 57
                    color: "transparent"
                    border.color: "#E6EAF3"
                    border.width: 1
                }

                Rectangle
                {
                    anchors.centerIn: parent
                    width: 112
                    height: 112
                    radius: 56
                    color: "#FFFFFF"
                }

                Cover
                {
                    id: earCover
                    anchors.centerIn: parent
                    width: 104
                    height: 104
                    circle: true
                    source: card.cover

                    RotationAnimator on rotation
                    {
                        from: 0
                        to: 360
                        duration: 26000
                        loops: Animation.Infinite
                        running: card.playing
                    }
                }
                }
            }

            // 曲名
            Text
            {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                topPadding: 10
                text: card.name.length > 0 ? card.name : "未选择"
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.bold: true
                color: Theme.text
            }

            // 进度
            Item
            {
                width: parent.width
                height: 20

                Text
                {
                    id: tPos
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    text: Theme.ms(card.pos)
                    font.family: Theme.monoFont
                    font.pixelSize: 10
                    color: Theme.text3
                }

                Text
                {
                    id: tDur
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Theme.ms(card.dur)
                    font.family: Theme.monoFont
                    font.pixelSize: 10
                    color: Theme.text3
                }

                AppSlider
                {
                    anchors.left: tPos.right
                    anchors.leftMargin: 8
                    anchors.right: tDur.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    from: 0
                    to: Math.max(1, card.dur)
                    value: card.pos
                    accent: card.accent
                    onMoved: (v) => card.sought(v)
                }
            }

            // 播放 + 音量
            Item
            {
                width: parent.width
                height: 38

                Rectangle
                {
                    id: playBtn
                    width: 36
                    height: 36
                    radius: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: card.accent

                    Icon
                    {
                        anchors.centerIn: parent
                        name: card.playing ? "pause" : "play"
                        size: 15
                        color: "#FFFFFF"
                    }

                    MouseArea
                    {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.toggled()
                    }
                }

                Icon
                {
                    id: volIcon
                    anchors.left: playBtn.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    name: "volume"
                    size: 14
                    color: Theme.iconGray
                }

                Text
                {
                    id: volNum
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(card.volume * 100)
                    font.family: Theme.monoFont
                    font.pixelSize: 10
                    color: Theme.faint
                }

                AppSlider
                {
                    anchors.left: volIcon.right
                    anchors.leftMargin: 8
                    anchors.right: volNum.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    from: 0
                    to: 1
                    value: card.volume
                    accent: card.accent
                    onMoved: (v) => card.volumeMoved(v)
                }
            }
        }
    }

    // ================= 右列：徽标 + 歌词 =================
    Item
    {
        id: rightCol
        anchors.left: leftCol.right
        anchors.leftMargin: 20
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Column
        {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 0

            Rectangle
            {
                width: badgeTxt.width + 24
                height: 26
                radius: 10
                color: card.accentSoft

                Text
                {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: card.badgeText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.bold: true
                    color: card.accent
                }
            }

            Item { width: 1; height: 14 }

            ListView
            {
                id: lrcList
                width: parent.width
                height: 216
                clip: true
                model: card.lrc
                spacing: 0
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item
                {
                    width: lrcList.width
                    height: active ? 44 : 38

                    readonly property bool active: index === card.activeIdx
                    readonly property bool past: index < card.activeIdx

                    Text
                    {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        text: modelData.text
                        elide: Text.ElideRight
                        font.family: Theme.uiFont
                        font.pixelSize: parent.active ? 18 : 15.5
                        font.bold: parent.active
                        color: parent.active ? card.accent : (parent.past ? Theme.text4 : Theme.text3)
                    }
                }
            }
        }
    }
}
