import QtQuick
import QtQuick.Controls
import QtMultimedia
import Qt5Compat.GraphicalEffects
import ariaplayer

// 播放页：模糊封面/视频背景 + 黑胶唱片 + 环形频谱 + 滚动歌词
Item
{
    id: playRoot
    objectName: "playPage"

    property var stack: null
    property var bars: []
    property int curIdx: -1
    property bool videoError: false

    readonly property bool videoActive: app.playback.videoPath != "" && !videoError

    Component.onCompleted:
    {
        if (!stack)
            stack = StackView.view
        calcCur()
    }

    // ================= 歌词当前行 =================
    function calcCur()
    {
        var list = app.playback.musicLrc
        if (!list || list.length === 0)
        {
            curIdx = -1
            return
        }
        var pos = app.playback.musicPosition + app.ui.lyricOffset
        var idx = -1
        for (var i = 0; i < list.length; i++)
        {
            if (i === list.length - 1)
            {
                idx = i
                break
            }
            if (pos >= list[i].time && pos < list[i + 1].time)
            {
                idx = i
                break
            }
        }
        curIdx = idx
    }

    onCurIdxChanged:
    {
        if (!lrcView.moving && curIdx >= 0)
            lrcView.positionViewAtIndex(curIdx, ListView.Center)
    }

    onBarsChanged: spCanvas.requestPaint()

    Connections
    {
        target: app.playback

        function onMusicPositionChanged() { playRoot.calcCur() }
        function onMusicLrcChanged() { playRoot.calcCur() }
        function onMusicChanged() { playRoot.calcCur() }
        function onLyricOffsetChanged() { playRoot.calcCur() }
        function onVideoPathChanged() { playRoot.videoError = false }
    }

    Connections
    {
        target: app.analyzer

        function onSpectrumChanged(data)
        {
            playRoot.bars = data
        }
    }

    // ================= 背景 =================
    Rectangle
    {
        anchors.fill: parent
        color: "#EEF2FA"
        z: 0
    }

    // 模糊封面（缩略图 + 平滑放大，模拟 blur(70px)）
    Image
    {
        anchors.centerIn: parent
        width: parent.width * 1.16
        height: parent.height * 1.16
        visible: !playRoot.videoActive
        source: Theme.cover(app.playback.currentMusicCover)
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(64, 36)
        smooth: true
        opacity: 0.85
        z: 0
    }

    // 全屏视频背景（有视频文件时显示，静音循环）
    VideoOutput
    {
        id: bgVideo
        anchors.fill: parent
        visible: playRoot.videoActive
        fillMode: VideoOutput.PreserveAspectCrop
        z: 0
    }

    MediaPlayer
    {
        id: bgPlayer
        videoOutput: bgVideo
        source: playRoot.videoActive ? Theme.url(app.playback.videoPath) : ""
        autoPlay: true
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput { volume: 0 }

        onMediaStatusChanged:
        {
            if (mediaStatus === MediaPlayer.InvalidMedia)
                playRoot.videoError = true
        }
        onErrorOccurred:
        {
            if (error !== MediaPlayer.NoError)
                playRoot.videoError = true
        }
    }

    // 白色渐变遮罩（静态模糊封面时保留 mockup 的白纱；视频背景时只留很淡一层）
    Rectangle
    {
        anchors.fill: parent
        z: 1
        opacity: playRoot.videoActive ? 0.15 : 0.4
        gradient: Gradient
        {
            GradientStop { position: 0.0; color: "#94FFFFFF" }
            GradientStop { position: 0.45; color: "#9EF7F9FD" }
            GradientStop { position: 1.0; color: "#E6EEF2FA" }
        }
    }

    // ================= 返回 =================
    Rectangle
    {
        id: backBtn
        x: 20
        y: 20
        z: 10
        height: 34
        radius: 17
        width: backRow.width + 32
        color: backMouse.containsMouse ? "#FFFFFF" : "#DBFFFFFF"
        border.color: "#FFFFFF"
        border.width: 1

        Item
        {
            id: backRow
            anchors.centerIn: parent
            width: backTxt.width
            height: 16

            Text
            {
                id: backTxt
                anchors.centerIn: parent
                text: "← 返回"
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: backMouse.containsMouse ? Theme.text : "#4A5164"
            }
        }

        MouseArea
        {
            id: backMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked:
            {
                if (playRoot.stack)
                    playRoot.stack.pop()
                app.playback.stopPreview()
            }
        }
    }

    // ================= 黑胶舞台 =================
    Item
    {
        id: vinylStage
        x: 64
        y: 78
        width: 460
        height: 460
        z: 3

        // 红色柔光
        Canvas
        {
            anchors.centerIn: parent
            width: 440
            height: 440
            onPaint:
            {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var c = width / 2
                var g = ctx.createRadialGradient(c, c, 0, c, c, c)
                g.addColorStop(0.0, "rgba(240,90,90,0.16)")
                g.addColorStop(0.46, "rgba(240,90,90,0.04)")
                g.addColorStop(0.7, "rgba(240,90,90,0)")
                g.addColorStop(1.0, "rgba(240,90,90,0)")
                ctx.fillStyle = g
                ctx.beginPath()
                ctx.arc(c, c, c, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        // 环形频谱
        Canvas
        {
            id: spCanvas
            anchors.centerIn: parent
            width: 440
            height: 440
            opacity: 0.8

            onWidthChanged: requestPaint()

            onPaint:
            {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var cx = width / 2
                var cy = height / 2

                // 基准圆
                ctx.lineWidth = 1
                ctx.strokeStyle = "#D6DCEA"
                ctx.beginPath()
                ctx.arc(cx, cy, 160, 0, Math.PI * 2)
                ctx.stroke()

                // 虚线引导圆
                ctx.strokeStyle = "#DDE2EE"
                ctx.setLineDash([1, 6])
                ctx.beginPath()
                ctx.arc(cx, cy, 208, 0, Math.PI * 2)
                ctx.stroke()
                ctx.setLineDash([])

                // 四个方向刻度
                ctx.strokeStyle = "#B9C1D4"
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                for (var t = 0; t < 4; t++)
                {
                    var ta = t * Math.PI / 2 - Math.PI / 2
                    ctx.beginPath()
                    ctx.moveTo(cx + Math.cos(ta) * 202, cy + Math.sin(ta) * 202)
                    ctx.lineTo(cx + Math.cos(ta) * 208, cy + Math.sin(ta) * 208)
                    ctx.stroke()
                }

                // 128 根频谱条
                var bars = playRoot.bars
                var hasBars = bars && bars.length > 0
                ctx.strokeStyle = "#F05A5A"

                for (var i = 0; i < 128; i++)
                {
                    var v = 0
                    if (hasBars)
                    {
                        v = Number(bars[i % bars.length]) * 50
                        if (v > 32) v = 32
                        if (v < 1.2) v = 1.2
                    }
                    else
                    {
                        // 无频谱数据时的静态装饰条
                        v = 5 + 9 * Math.abs(Math.sin(i * 0.55) * 0.6 + Math.sin(i * 0.21 + 1.3) * 0.4) + 5 * Math.abs(Math.sin(i * 1.31))
                    }

                    var ang = (i / 128) * Math.PI * 2 - Math.PI / 2
                    var r0 = 170
                    ctx.globalAlpha = 0.42 + 0.33 * Math.min(1, v / 28)
                    ctx.lineWidth = 1.6
                    ctx.beginPath()
                    ctx.moveTo(cx + Math.cos(ang) * r0, cy + Math.sin(ang) * r0)
                    ctx.lineTo(cx + Math.cos(ang) * (r0 + v), cy + Math.sin(ang) * (r0 + v))
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
        }

        // 黑胶唱片
        Item
        {
            id: vinyl
            width: 334
            height: 334
            anchors.centerIn: parent

            DropShadow
            {
                anchors.fill: discBase
                source: discBase
                radius: 24
                samples: 25
                color: "#593C486E"
                verticalOffset: 16
                cached: true
            }

            Rectangle
            {
                id: discBase
                anchors.centerIn: parent
                width: 334
                height: 334
                radius: 167
                color: "#34343C"
            }

            Rectangle
            {
                anchors.centerIn: parent
                width: 332
                height: 332
                radius: 166
                color: "#1F1F24"
            }

            Rectangle
            {
                anchors.centerIn: parent
                width: 320
                height: 320
                radius: 160
                color: "#151518"
            }

            Canvas
            {
                anchors.centerIn: parent
                width: 320
                height: 320

                onPaint:
                {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var c = width / 2
                    var g = ctx.createRadialGradient(c, c, 0, c, c, 160)
                    g.addColorStop(0.0, "#2A2A30")
                    g.addColorStop(0.35, "#2A2A30")
                    g.addColorStop(0.37, "#151518")
                    g.addColorStop(1.0, "#151518")
                    ctx.fillStyle = g
                    ctx.beginPath()
                    ctx.arc(c, c, 160, 0, Math.PI * 2)
                    ctx.fill()

                    ctx.strokeStyle = "rgba(255,255,255,0.045)"
                    ctx.lineWidth = 1.6
                    for (var r = 66; r <= 156; r += 11)
                    {
                        ctx.beginPath()
                        ctx.arc(c, c, r, 0, Math.PI * 2)
                        ctx.stroke()
                    }
                }
            }

            // 旋转封面
            Rectangle
            {
                anchors.centerIn: parent
                width: 204
                height: 204
                radius: 102
                color: "#0C0C0E"
            }

            Cover
            {
                id: vinylCover
                anchors.centerIn: parent
                width: 196
                height: 196
                circle: true
                source: app.playback.currentMusicCover

                RotationAnimator on rotation
                {
                    from: 0
                    to: 360
                    duration: 26000
                    loops: Animation.Infinite
                    running: app.playback.playing
                }
            }

            // 中心孔
            Rectangle
            {
                width: 14
                height: 14
                radius: 7
                anchors.centerIn: parent
                color: "#141416"
                border.color: "#3C3C44"
                border.width: 2
                z: 3
            }
        }

        // 唱臂
        Item
        {
            id: tonearm
            width: 160
            height: 240
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.top: parent.top
            anchors.topMargin: 18

            transform: Rotation
            {
                origin.x: 132
                origin.y: 16
                angle: -4
            }

            Rectangle
            {
                id: pivot
                x: 112
                y: 0
                width: 48
                height: 48
                radius: 24
                border.color: "#FFFFFF"
                border.width: 2
                gradient: Gradient
                {
                    GradientStop { position: 0.0; color: "#E6E9F2" }
                    GradientStop { position: 0.58; color: "#B9C1D2" }
                    GradientStop { position: 1.0; color: "#8F98AD" }
                }
            }

            Rectangle
            {
                x: 134
                y: 42
                width: 6
                height: 150
                radius: 3
                gradient: Gradient
                {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#AEB6C8" }
                    GradientStop { position: 0.46; color: "#E9ECF4" }
                    GradientStop { position: 1.0; color: "#8F98AD" }
                }

                transform: Rotation
                {
                    origin.x: 3
                    origin.y: 0
                    angle: 24
                }
            }

            Rectangle
            {
                x: 82
                y: 172
                width: 20
                height: 36
                radius: 8
                gradient: Gradient
                {
                    GradientStop { position: 0.0; color: "#7E8699" }
                    GradientStop { position: 1.0; color: "#4A5164" }
                }

                transform: Rotation
                {
                    origin.x: 10
                    origin.y: 18
                    angle: 24
                }
            }
        }
    }

    // ================= 曲名 / 歌手 =================
    Item
    {
        id: plyInfo
        x: vinylStage.x + vinylStage.width + 46
        y: 52
        z: 4
        width: playRoot.width - x - 36
        height: 56

        Text
        {
            id: plyTitle
            text: app.playback.currentMusicName.length > 0 ? app.playback.currentMusicName : "未播放"
            font.family: Theme.uiFont
            font.pixelSize: 22
            font.bold: true
            font.letterSpacing: 0.5
            color: Theme.text
            elide: Text.ElideRight
            width: parent.width
        }

        Text
        {
            anchors.top: plyTitle.bottom
            anchors.topMargin: 6
            width: parent.width
            text: app.playback.currentMusicSinger
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: Theme.muted
        }
    }

    // ================= 歌词 + 滑条 =================
    Item
    {
        id: lyricBlock
        anchors.left: vinylStage.right
        anchors.leftMargin: 46
        anchors.right: parent.right
        anchors.rightMargin: 36
        anchors.top: parent.top
        anchors.topMargin: 112
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        z: 4

        ListView
        {
            id: lrcView
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: ctls.top
            clip: true
            model: app.playback.musicLrc
            spacing: 0
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item
            {
                width: lrcView.width
                height: active ? 58 : 44

                readonly property bool active: index === playRoot.curIdx
                readonly property bool past: index < playRoot.curIdx

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    text: modelData.text + (parent.active ? "  ♪" : "")
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: parent.active ? 24 : 17
                    font.bold: parent.active
                    color: parent.active ? Theme.red : (parent.past ? Theme.text4 : Theme.text3)

                    Behavior on font.pixelSize { NumberAnimation { duration: 150 } }
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
            }
        }

        // 底部控制条：音量 + 歌词偏移
        Item
        {
            id: ctls
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 46

            Rectangle
            {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 1
                color: "#E3E7F1"
            }

            Row
            {
                anchors.fill: parent
                spacing: 24

                // 音量
                Item
                {
                    width: (ctls.width - 24) / 2
                    height: 46

                    Icon
                    {
                        id: volIcon
                        x: 0
                        anchors.verticalCenter: parent.verticalCenter
                        name: "volume"
                        size: 14
                        color: Theme.iconGray
                    }

                    Text
                    {
                        id: volLabel
                        anchors.left: volIcon.right
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "音量"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text2
                    }

                    Text
                    {
                        id: volVal
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(app.playback.volume * 100) + "%"
                        font.family: Theme.monoFont
                        font.pixelSize: 10
                        color: Theme.faint
                    }

                    AppSlider
                    {
                        anchors.left: volLabel.right
                        anchors.leftMargin: 8
                        anchors.right: volVal.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        from: 0
                        to: 1
                        value: app.playback.volume
                        accent: Theme.red
                        onMoved: (v) => app.playback.volume = v
                    }
                }

                // 歌词偏移
                Item
                {
                    width: (ctls.width - 24) / 2
                    height: 46

                    Icon
                    {
                        id: offIcon
                        x: 0
                        anchors.verticalCenter: parent.verticalCenter
                        name: "clock"
                        size: 14
                        color: Theme.iconGray
                    }

                    Text
                    {
                        id: offLabel
                        anchors.left: offIcon.right
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "歌词偏移"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text2
                    }

                    Text
                    {
                        id: offVal
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        horizontalAlignment: Text.AlignRight
                        text: Theme.offsetText(app.ui.lyricOffset)
                        font.family: Theme.monoFont
                        font.pixelSize: 10
                        color: Theme.faint
                    }

                    AppSlider
                    {
                        anchors.left: offLabel.right
                        anchors.leftMargin: 8
                        anchors.right: offVal.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        from: -5000
                        to: 5000
                        stepSize: 100
                        centerMark: true
                        value: app.ui.lyricOffset
                        accent: Theme.red
                        onMoved: (v) => app.ui.lyricOffset = v
                    }
                }
            }
        }
    }
}
