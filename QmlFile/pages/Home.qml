import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtMultimedia
import Qt5Compat.GraphicalEffects
import ariaplayer

// 首页：顶栏 + 侧边栏 + 曲库内容（音乐 / 双耳 / 背景图片 三个 tab）+ 悬停预览
Item
{
    id: homeRoot
    objectName: "homePage"

    property var stack: null
    property int panelMode: app.ui.panelModel

    property int pendingKind: -1
    property string pendingPath: ""
    property bool previewIsImage: false
    property bool pvVideoOk: true
    property int detIndex: -1

    readonly property bool showImagePreview: previewIsImage && app.playback.previewPath != ""
    readonly property bool showVideoPreview: !previewIsImage && app.playback.previewPath != "" && pvVideoOk
    readonly property bool idleCover: !showImagePreview && !showVideoPreview
    readonly property bool previewOn: showImagePreview || showVideoPreview || pendingPath !== ""
    readonly property string tagText: Theme.basename(pendingPath !== "" ? pendingPath : app.playback.previewPath)
    readonly property int curCount: panelMode === 0 ? musicList.count : (panelMode === 1 ? dblList.count : imgList.count)

    readonly property string pageTitle: panelMode === 0 ? "音乐列表" : (panelMode === 1 ? "双耳分听" : "背景图片")
    readonly property string pageMeta: "AriaPlayer · 共 " + curCount + " "
                                          + (panelMode === 0 ? "首 · 本地曲库" : (panelMode === 1 ? "组双耳条目" : "张背景"))

    Component.onCompleted:
    {
        if (!stack)
            stack = StackView.view
        app.background.setbgImage()
    }

    // ================= 悬停预览 =================
    Timer
    {
        id: hoverTimer
        repeat: false
        onTriggered: homeRoot.doPreview(homeRoot.pendingKind, homeRoot.pendingPath)
    }

    Timer
    {
        id: stopTimer
        repeat: false
        interval: 500
        onTriggered: homeRoot.stopPreview()
    }

    function stopPreview()
    {
        homeRoot.previewIsImage = false
        homeRoot.pendingPath = ""
        homeRoot.pendingKind = -1
        app.playback.playPreviewMusic("")
    }

    function beginPreview(kind, path)
    {
        homeRoot.pendingKind = kind
        homeRoot.pendingPath = path
        stopTimer.stop()
        hoverTimer.interval = kind === 0 ? 800 : 500
        hoverTimer.restart()
    }

    function endPreview(kind)
    {
        hoverTimer.stop()
        if (kind === 0)
        {
            stopTimer.restart()
        }
        else
        {
            stopTimer.stop()
            stopPreview()
        }
    }

    function doPreview(kind, path)
    {
        if (kind === 2)
        {
            homeRoot.previewIsImage = true
            homeRoot.pvVideoOk = true
            app.playback.playPreviewImage(path)
        }
        else
        {
            homeRoot.previewIsImage = false
            homeRoot.pvVideoOk = true
            app.playback.playPreviewMusic(path)
        }
    }

    // ================= 操作 =================
    function pickTab(k)
    {
        panelMode = k
        app.ui.panelModel = k
        if (k === 0)
        {
            app.playback.setNormMusiclist(app.playback.getAllPaths())
            app.doublePlayer.stopRightMusic()
            app.doublePlayer.stopLeftMusic()
        }
        else
        {
            app.playback.Pause()
        }
    }

    function playMusicRow(path)
    {
        if (!stack)
            return
        stack.push("Play.qml")
        stack.currentItem.stack = stack
        app.playback.playMusic(path)
        app.playback.playVideo(path)
        app.analyzer.loadMusic(path)
    }

    function openDualRow(path)
    {
        if (!stack)
            return
        stack.push("PlayDouble.qml")
        stack.currentItem.stack = stack
        app.doublePlayer.loadDoubleMusic(path)
    }

    function playAll()
    {
        if (musicList.count <= 0)
            return
        var p = ""
        var it = musicList.itemAtIndex(0)
        if (it && it.trackPath !== undefined)
            p = it.trackPath
        if (p.length === 0)
        {
            var paths = app.playback.getAllPaths()
            if (paths.length > 0)
                p = paths[0]
        }
        if (p.length > 0)
            playMusicRow(p)
    }

    function togglePlayPage()
    {
        if (!stack)
            return
        var cur = stack.currentItem
        var on = cur && (cur.objectName === "playPage" || cur.objectName === "doublePage")
        if (on)
        {
            stack.pop()
            app.playback.stopPreview()
        }
        else
        {
            stack.push("Play.qml")
            stack.currentItem.stack = stack
            app.playback.playVideo(app.playback.currentMusicName)
        }
    }

    function handleFile(path, ext)
    {
        if (["mp3", "wav", "flac"].indexOf(ext) !== -1)
            app.library.addMusic(path)
        else if (["jpg", "jpeg", "png", "bmp"].indexOf(ext) !== -1)
            app.background.setbgImage(path)
        else if (ext === "onnx")
            app.modelManager.replaceModel(path)
        else
            console.log("不支持的文件类型:", ext)
    }

    function dualTitle(n)
    {
        var s = (n === undefined || n === null) ? "" : n.toString()
        if (s.indexOf("+") >= 0)
            return s.replace("+", " <font color='#F05A5A'>+</font> ")
        return s
    }

    // ================= 顶栏 =================
    Item
    {
        id: chrome
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
        height: 54

        DropShadow
        {
            anchors.fill: chromeBg
            source: chromeBg
            radius: 24
            samples: 25
            color: "#1A606E96"
            verticalOffset: 8
            cached: true
        }

        Rectangle
        {
            id: chromeBg
            anchors.fill: parent
            radius: 22
            color: Theme.panel
            border.color: "#FFFFFF"
            border.width: 1
        }

        // 导航圆钮（装饰 / 返回可用）
        Item
        {
            id: hist
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 62
            height: 28

            Rectangle
            {
                x: 0
                width: 28
                height: 28
                radius: 14
                color: backMouse.containsMouse ? "#FFFFFF" : "#F2F5FB"
                border.color: "#E7EBF4"
                border.width: 1

                Icon
                {
                    anchors.centerIn: parent
                    name: "back"
                    size: 14
                    color: backMouse.containsMouse ? Theme.text : "#7B8498"
                }

                MouseArea
                {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked:
                    {
                        if (homeRoot.stack && homeRoot.stack.depth > 1)
                            homeRoot.stack.pop()
                    }
                }
            }

            Rectangle
            {
                x: 34
                width: 28
                height: 28
                radius: 14
                opacity: 0.45
                color: "#F2F5FB"
                border.color: "#E7EBF4"
                border.width: 1

                Icon
                {
                    anchors.centerIn: parent
                    name: "fwd"
                    size: 14
                    color: "#7B8498"
                }
            }
        }

        Text
        {
            id: chromeTitle
            anchors.left: hist.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "Music"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.bold: true
            font.letterSpacing: 0.4
            color: Theme.text
        }

        // 搜索框（占位，搜索功能后续接入）
        Rectangle
        {
            id: searchBox
            anchors.left: chromeTitle.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 244
            height: 34
            radius: 17
            color: "#F2F5FB"
            border.color: "#E9ECF5"
            border.width: 1

            Icon
            {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 15
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 14
                color: Theme.faint
            }

            Text
            {
                anchors.left: searchIcon.right
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: "搜索音乐、歌手"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Theme.faint
            }
        }

        // 右侧：Tools + 头像
        Item
        {
            id: toolsBtn
            width: toolsRow.width + 24
            height: 34
            anchors.right: avatar.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            Rectangle
            {
                anchors.fill: parent
                radius: 17
                color: (toolsMouse.containsMouse || toolsMenu.visible) ? "#F2F5FB" : "transparent"
            }

            Item
            {
                id: toolsRow
                anchors.centerIn: parent
                width: toolsIcon.width + 6 + toolsLabel.width + 6 + toolsChev.width
                height: 16

                Icon
                {
                    id: toolsIcon
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    name: "sliders"
                    size: 14
                    color: toolsMouse.containsMouse ? Theme.text : Theme.text2
                }

                Text
                {
                    id: toolsLabel
                    anchors.left: toolsIcon.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Tools"
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: toolsMouse.containsMouse ? Theme.text : Theme.text2
                }

                Icon
                {
                    id: toolsChev
                    anchors.left: toolsLabel.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevron"
                    size: 10
                    color: Theme.faint
                }
            }

            MouseArea
            {
                id: toolsMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: toolsMenu.popup()
            }

            Menu
            {
                id: toolsMenu
                padding: 6

                background: Rectangle
                {
                    implicitWidth: 208
                    implicitHeight: 228
                    radius: 16
                    color: "#FFFFFF"
                    border.color: "#EDF0F7"
                    border.width: 1
                }

                ThemedMenuItem
                {
                    text: "添加音乐"
                    onTriggered: musicDialog.open()
                }
                ThemedMenuItem
                {
                    text: "选择背景"
                    onTriggered: imageDialog.open()
                }
                ThemedMenuItem
                {
                    text: "双耳分听"
                    onTriggered:
                    {
                        binauralDialog.leftPath = ""
                        binauralDialog.leftName = ""
                        binauralDialog.reselect = false
                        binauralDialog.open()
                    }
                }
                ThemedMenuItem
                {
                    text: "歌词颜色"
                    onTriggered: lrcColorDialog.open()
                }
                ThemedMenuItem
                {
                    text: "频谱颜色"
                    onTriggered: spectrumColorDialog.open()
                }
                ThemedMenuItem
                {
                    text: "更换模型(.onnx文件)"
                    onTriggered: modelDialog.open()
                }
            }
        }

        Rectangle
        {
            id: avatar
            width: 30
            height: 30
            radius: 15
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient
            {
                GradientStop { position: 0.0; color: "#FF8F8F" }
                GradientStop { position: 1.0; color: "#F05A5A" }
            }

            Text
            {
                anchors.centerIn: parent
                text: "A"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.bold: true
                color: "#FFFFFF"
            }
        }
    }

    // ================= 主体 =================
    Item
    {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: chrome.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 10

        // ---------- 侧边栏 ----------
        Item
        {
            id: sideWrap
            width: 190
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            DropShadow
            {
                anchors.fill: sideBg
                source: sideBg
                radius: 24
                samples: 25
                color: "#1A606E96"
                verticalOffset: 10
                cached: true
            }

            Rectangle
            {
                id: sideBg
                anchors.fill: parent
                radius: 26
                color: Theme.panel
                border.color: "#FFFFFF"
                border.width: 1
            }

            // logo
            Item
            {
                id: logoRow
                x: 20
                y: 18
                width: 150
                height: 30

                Rectangle
                {
                    id: logoMark
                    width: 30
                    height: 30
                    radius: 15
                    anchors.verticalCenter: parent.verticalCenter
                    gradient: Gradient
                    {
                        GradientStop { position: 0.0; color: "#FF8F8F" }
                        GradientStop { position: 1.0; color: "#F05A5A" }
                    }

                    Icon
                    {
                        anchors.centerIn: parent
                        name: "moon"
                        size: 17
                        color: "#FFFFFF"
                    }
                }

                Text
                {
                    anchors.left: logoMark.right
                    anchors.leftMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    text: "AriaPlayer"
                    font.family: Theme.uiFont
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.text
                }
            }

            Text
            {
                id: navGroup1
                x: 22
                anchors.top: logoRow.bottom
                anchors.topMargin: 16
                text: "在线音乐"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: "#A4ABBC"
            }

            Column
            {
                id: navItems
                x: 10
                anchors.top: navGroup1.bottom
                anchors.topMargin: 6
                width: 170
                spacing: 0

                Repeater
                {
                    model: [
                        { "label": "音乐列表", "icon": "music" },
                        { "label": "双耳分听", "icon": "binaural" },
                        { "label": "背景图片", "icon": "image" }
                    ]

                    Rectangle
                    {
                        width: 170
                        height: 40
                        radius: 14
                        readonly property bool active: homeRoot.panelMode === index
                        color: active ? Theme.redSoft : (navMouse.containsMouse ? "#F3F6FC" : "transparent")

                        Icon
                        {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            name: modelData.icon
                            size: 18
                            color: parent.active ? Theme.red : "#8E96AA"
                        }

                        Text
                        {
                            x: 40
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            font.family: Theme.uiFont
                            font.pixelSize: 14
                            font.bold: parent.active
                            color: parent.active ? Theme.red : Theme.text2
                        }

                        MouseArea
                        {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: homeRoot.pickTab(index)
                        }
                    }
                }
            }

            Text
            {
                id: navGroup2
                x: 22
                anchors.top: navItems.bottom
                anchors.topMargin: 16
                text: "正在播放"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: "#A4ABBC"
            }

            // 正在播放卡片
            Rectangle
            {
                id: sideNow
                x: 10
                anchors.top: navGroup2.bottom
                anchors.topMargin: 6
                width: 170
                height: 52
                radius: 14
                color: nowMouse.containsMouse ? "#F3F6FC" : "transparent"

                Cover
                {
                    id: snCover
                    x: 8
                    width: 40
                    height: 40
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    source: app.playback.currentMusicCover
                }

                EqBars
                {
                    id: snEq
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    running: app.playback.playing
                    visible: app.playback.playing
                }

                Column
                {
                    anchors.left: snCover.right
                    anchors.leftMargin: 9
                    anchors.right: snEq.visible ? snEq.left : parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text
                    {
                        width: parent.width
                        text: app.playback.currentMusicName.length > 0 ? app.playback.currentMusicName : "未播放"
                        elide: Text.ElideRight
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.text
                    }

                    Text
                    {
                        width: parent.width
                        text: app.playback.currentMusicSinger
                        elide: Text.ElideRight
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: "#8E96AA"
                    }
                }

                MouseArea
                {
                    id: nowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: homeRoot.togglePlayPage()
                }
            }

            // 底部：任务进度 + 背景透明度
            Column
            {
                id: sideBottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.bottomMargin: 12
                spacing: 10

                // 任务进度卡（app.tasks.taskName 非空才出现）
                Rectangle
                {
                    visible: app.tasks.taskName !== ""
                    width: sideBottom.width
                    height: taskCol.implicitHeight + 20
                    radius: 16
                    color: "#F7F9FD"
                    border.color: "#EDF0F7"
                    border.width: 1

                    Column
                    {
                        id: taskCol
                        x: 12
                        y: 10
                        width: parent.width - 24
                        spacing: 4

                        Item
                        {
                            width: parent.width
                            height: 14

                            Rectangle
                            {
                                width: 5
                                height: 5
                                radius: 2.5
                                color: Theme.red
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text
                            {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: app.tasks.taskName
                                elide: Text.ElideRight
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                color: Theme.text2
                            }
                        }

                        Text
                        {
                            text: "处理进度: " + app.tasks.progress + "%"
                            font.family: Theme.monoFont
                            font.pixelSize: 10
                            color: Theme.red
                        }

                        Rectangle
                        {
                            width: parent.width
                            height: 4
                            radius: 2
                            color: "#E7EBF4"

                            Rectangle
                            {
                                height: parent.height
                                radius: 2
                                color: Theme.red
                                width: parent.width * Math.max(0, Math.min(1, app.tasks.progress / 100.0))

                                Behavior on width { NumberAnimation { duration: 250 } }
                            }
                        }
                    }
                }

                // 背景透明度（半透明白胶囊底，壁纸上也能看清）
                Item
                {
                    width: sideBottom.width
                    height: 32

                    Rectangle
                    {
                        anchors.fill: parent
                        radius: 12
                        color: "#99FFFFFF"
                        border.color: "#FFFFFF"
                        border.width: 1
                    }

                    Icon
                    {
                        id: bgIcon
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        name: "layers"
                        size: 14
                        color: Theme.text2
                    }

                    Text
                    {
                        id: bgLabel
                        anchors.left: bgIcon.right
                        anchors.leftMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        text: "背景"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text2
                    }

                    Text
                    {
                        id: bgNum
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(app.ui.transprant * 100) + "%"
                        font.family: Theme.monoFont
                        font.pixelSize: 10
                        color: Theme.text2
                    }

                    AppSlider
                    {
                        anchors.left: bgLabel.right
                        anchors.leftMargin: 7
                        anchors.right: bgNum.left
                        anchors.rightMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        from: 0
                        to: 1
                        value: app.ui.transprant
                        accent: Theme.red
                        trackColor: "#D5DAE6"
                        onMoved: (v) => app.ui.transprant = v
                    }
                }
            }
        }

        // ---------- 内容面板 ----------
        Item
        {
            id: contentWrap
            anchors.left: sideWrap.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            DropShadow
            {
                anchors.fill: contentBg
                source: contentBg
                radius: 24
                samples: 25
                color: "#1A606E96"
                verticalOffset: 10
                cached: true
            }

            Rectangle
            {
                id: contentBg
                anchors.fill: parent
                radius: 28
                color: Theme.panel
                border.color: "#FFFFFF"
                border.width: 1
            }

            Item
            {
                id: contentInner
                anchors.fill: parent
                anchors.leftMargin: 26
                anchors.rightMargin: 26
                anchors.topMargin: 22
                anchors.bottomMargin: 16

                // ===== 列表头（封面 = 预览面板） =====
                Item
                {
                    id: plHead
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 168

                    DropShadow
                    {
                        anchors.fill: coverBox
                        source: coverBox
                        radius: 20
                        samples: 21
                        color: "#3350628C"
                        verticalOffset: 8
                        cached: true
                    }

                    Rectangle
                    {
                        id: coverBox
                        width: 168
                        height: 168
                        radius: 22
                        color: "#E9EDF6"
                        border.color: "#FFFFFF"
                        border.width: 2
                        anchors.left: parent.left
                        anchors.top: parent.top

                        // 预览/空闲封面（圆角遮罩）
                        Item
                        {
                            id: pvArea
                            anchors.fill: parent
                            anchors.margins: 2
                            layer.enabled: true
                            layer.effect: OpacityMask
                            {
                                maskSource: Rectangle
                                {
                                    width: pvArea.width
                                    height: pvArea.height
                                    radius: 20
                                    color: "white"
                                }
                            }

                            Cover
                            {
                                anchors.fill: parent
                                radius: 0
                                visible: homeRoot.idleCover
                                source: app.playback.currentMusicCover
                            }

                            Image
                            {
                                anchors.fill: parent
                                visible: homeRoot.showImagePreview
                                source: homeRoot.showImagePreview ? Theme.url(app.playback.previewPath) : ""
                                fillMode: Image.PreserveAspectCrop
                            }

                            VideoOutput
                            {
                                id: homeOutput
                                anchors.fill: parent
                                visible: homeRoot.showVideoPreview
                                fillMode: VideoOutput.PreserveAspectCrop
                            }
                        }

                        // 预览文件标签
                        Rectangle
                        {
                            visible: homeRoot.previewOn && homeRoot.tagText.length > 0
                            x: 10
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 10
                            height: 24
                            radius: 12
                            width: tagLabel.width + 20
                            color: "#9E2A2E3A"

                            Text
                            {
                                id: tagLabel
                                anchors.centerIn: parent
                                text: homeRoot.tagText
                                font.family: Theme.monoFont
                                font.pixelSize: 10
                                color: "#FFFFFF"
                            }
                        }
                    }

                    // 预览用 MediaPlayer（悬停时播 video/<歌名>.mp4，无声循环）
                    MediaPlayer
                    {
                        id: homeMedia
                        videoOutput: homeOutput
                        source: homeRoot.showVideoPreview ? Theme.url(app.playback.previewPath) : ""
                        autoPlay: true
                        loops: MediaPlayer.Infinite

                        audioOutput: AudioOutput { volume: 0 }

                        onMediaStatusChanged:
                        {
                            if (mediaStatus === MediaPlayer.InvalidMedia)
                                homeRoot.pvVideoOk = false
                        }
                        onErrorOccurred: homeRoot.pvVideoOk = false
                    }

                    // 标题区
                    Rectangle
                    {
                        id: plBadge
                        anchors.left: coverBox.right
                        anchors.leftMargin: 22
                        anchors.top: coverBox.top
                        width: plBadgeText.width + 20
                        height: 22
                        radius: 8
                        color: Theme.redSoft

                        Text
                        {
                            id: plBadgeText
                            anchors.centerIn: parent
                            text: "列表"
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.red
                        }
                    }

                    Text
                    {
                        id: plTitle
                        anchors.left: plBadge.left
                        anchors.top: plBadge.bottom
                        anchors.topMargin: 8
                        text: homeRoot.pageTitle
                        font.family: Theme.uiFont
                        font.pixelSize: 26
                        font.bold: true
                        font.letterSpacing: 0.3
                        color: Theme.text
                    }

                    Text
                    {
                        id: plMeta
                        anchors.left: plBadge.left
                        anchors.top: plTitle.bottom
                        anchors.topMargin: 10
                        text: homeRoot.pageMeta
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.muted
                    }

                    Text
                    {
                        id: plHint
                        anchors.left: plBadge.left
                        anchors.top: plMeta.bottom
                        anchors.topMargin: 8
                        text: "悬停列表项 → 面板预览"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text3
                    }

                    // 播放全部
                    Rectangle
                    {
                        id: playAllBtn
                        visible: homeRoot.panelMode === 0 && homeRoot.curCount > 0
                        anchors.left: plBadge.left
                        anchors.top: plHint.bottom
                        anchors.topMargin: 14
                        width: playAllRow.width + 40
                        height: 36
                        radius: 18
                        color: playAllMouse.containsMouse ? Theme.redHi : Theme.red

                        Row
                        {
                            id: playAllRow
                            anchors.centerIn: parent
                            spacing: 6

                            Icon { name: "play"; size: 14; color: "#FFFFFF" }

                            Text
                            {
                                text: "播放全部"
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                color: "#FFFFFF"
                            }
                        }

                        MouseArea
                        {
                            id: playAllMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: homeRoot.playAll()
                        }
                    }
                }

                // ===== 歌曲表格 =====
                Item
                {
                    id: tableWrap
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: plHead.bottom
                    anchors.topMargin: 16
                    anchors.bottom: parent.bottom

                    // 表头
                    Item
                    {
                        id: thead
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        height: 34

                        Rectangle
                        {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: "#EEF1F8"
                        }

                        Text
                        {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: "#"
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: Theme.faint
                        }

                        Text
                        {
                            x: 78
                            anchors.verticalCenter: parent.verticalCenter
                            text: "曲目"
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: Theme.faint
                        }

                        Text
                        {
                            x: parent.width - 290
                            anchors.verticalCenter: parent.verticalCenter
                            text: "歌手"
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: Theme.faint
                        }
                    }

                    // 音乐列表
                    ListView
                    {
                        id: musicList
                        anchors.fill: parent
                        anchors.topMargin: 38
                        visible: homeRoot.panelMode === 0
                        model: app.library
                        spacing: 4
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: musicDelegate
                    }

                    // 双耳列表
                    ListView
                    {
                        id: dblList
                        anchors.fill: parent
                        anchors.topMargin: 38
                        visible: homeRoot.panelMode === 1
                        model: app.doubleEarLibrary
                        spacing: 4
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: dblDelegate
                    }

                    // 背景图片列表
                    ListView
                    {
                        id: imgList
                        anchors.fill: parent
                        anchors.topMargin: 38
                        visible: homeRoot.panelMode === 2
                        model: app.background
                        spacing: 4
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: imgDelegate
                    }

                    Text
                    {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 38 + 90
                        visible: homeRoot.curCount === 0
                        text: homeRoot.panelMode === 2 ? "No Image" : "No Music"
                        font.family: Theme.uiFont
                        font.pixelSize: 15
                        color: Theme.text3
                    }
                }
            }
        }
    }

    // ================= 列表委托 =================
    Component
    {
        id: musicDelegate

        Item
        {
            id: mRow
            property string trackPath: musicPath
            readonly property bool on: app.playback.currentMusicName === musicName
            readonly property bool hovered: mMouse.containsMouse

            width: musicList.width
            height: 54

            Rectangle
            {
                anchors.fill: parent
                radius: 14
                color: mRow.on ? Theme.redSoft : (mRow.hovered ? "#66FFFFFF" : "transparent")
            }

            // 序号 / 均衡器
            Item
            {
                x: 12
                width: 56
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !mRow.on
                    text: Theme.pad2(index + 1)
                    font.family: Theme.monoFont
                    font.pixelSize: 12
                    color: Theme.faint
                }

                EqBars
                {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: mRow.on
                    running: app.playback.playing
                    maxHeight: 13
                    levels: [0.38, 0.92, 0.62]
                }
            }

            // 封面 + 曲名
            Item
            {
                x: 78
                width: parent.width - 378
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Cover
                {
                    id: mCover
                    width: 40
                    height: 40
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    source: musicCover || ""
                }

                Text
                {
                    anchors.left: mCover.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: musicName
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 14
                    font.bold: mRow.on
                    color: mRow.on ? Theme.red : Theme.textRow
                }
            }

            // 歌手
            Text
            {
                x: parent.width - 290
                width: 220
                anchors.verticalCenter: parent.verticalCenter
                text: musicSinger
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Theme.muted
            }

            // 悬停播放图标
            Icon
            {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "play"
                size: 15
                color: Theme.red
                opacity: mRow.hovered ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 120 } }
            }

            MouseArea
            {
                id: mMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onEntered: homeRoot.beginPreview(0, musicPath)
                onExited: homeRoot.endPreview(0)

                onClicked: (mouse) =>
                {
                    if (mouse.button === Qt.RightButton)
                    {
                        homeRoot.detIndex = index
                        itemMenu.musicName = musicName
                        itemMenu.musicPath = musicPath
                        itemMenu.popup()
                    }
                    else
                    {
                        homeRoot.playMusicRow(musicPath)
                    }
                }
            }
        }
    }

    Component
    {
        id: dblDelegate

        Item
        {
            id: dRow
            readonly property bool hovered: dMouse.containsMouse

            width: dblList.width
            height: 54

            Rectangle
            {
                anchors.fill: parent
                radius: 14
                color: dRow.hovered ? "#66FFFFFF" : "transparent"
            }

            Item
            {
                x: 12
                width: 56
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Theme.pad2(index + 1)
                    font.family: Theme.monoFont
                    font.pixelSize: 12
                    color: Theme.faint
                }
            }

            Item
            {
                x: 78
                width: parent.width - 378
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Rectangle
                {
                    id: lrBadge
                    width: 40
                    height: 40
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#F2F5FB"
                    border.color: "#E4E8F2"
                    border.width: 1

                    Text
                    {
                        anchors.centerIn: parent
                        text: "L·R"
                        font.family: Theme.monoFont
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.red
                    }
                }

                Text
                {
                    anchors.left: lrBadge.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: homeRoot.dualTitle(musicName)
                    textFormat: Text.StyledText
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 14
                    color: Theme.textRow
                }
            }

            Text
            {
                x: parent.width - 290
                width: 220
                anchors.verticalCenter: parent.verticalCenter
                text: musicSinger
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Theme.muted
            }

            Icon
            {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "play"
                size: 15
                color: Theme.red
                opacity: dRow.hovered ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 120 } }
            }

            MouseArea
            {
                id: dMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onEntered: homeRoot.beginPreview(1, musicPath)
                onExited: homeRoot.endPreview(1)

                onClicked: (mouse) =>
                {
                    if (mouse.button === Qt.RightButton)
                    {
                        homeRoot.detIndex = index
                        itemMenu.musicName = musicName
                        itemMenu.musicPath = musicPath
                        itemMenu.popup()
                    }
                    else
                    {
                        homeRoot.openDualRow(musicPath)
                    }
                }
            }
        }
    }

    Component
    {
        id: imgDelegate

        Item
        {
            id: gRow
            readonly property bool hovered: gMouse.containsMouse

            width: imgList.width
            height: 54

            Rectangle
            {
                anchors.fill: parent
                radius: 14
                color: gRow.hovered ? "#66FFFFFF" : "transparent"
            }

            Item
            {
                x: 12
                width: 56
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Theme.pad2(index + 1)
                    font.family: Theme.monoFont
                    font.pixelSize: 12
                    color: Theme.faint
                }
            }

            Item
            {
                x: 78
                width: parent.width - 378
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                Cover
                {
                    id: gCover
                    width: 40
                    height: 40
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                    source: imagePath || ""
                }

                Text
                {
                    anchors.left: gCover.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: imageName
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 14
                    color: Theme.textRow
                }
            }

            // "设为背景" 胶囊
            Rectangle
            {
                x: parent.width - 290
                anchors.verticalCenter: parent.verticalCenter
                width: setbgText.width + 28
                height: 28
                radius: 14
                color: gRow.hovered ? Theme.redSoft : "#F8FAFD"
                border.color: gRow.hovered ? Theme.red : "#E2E6F0"
                border.width: 1

                Text
                {
                    id: setbgText
                    anchors.centerIn: parent
                    text: "设为背景"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: gRow.hovered ? Theme.red : Theme.muted
                }
            }

            MouseArea
            {
                id: gMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onEntered: homeRoot.beginPreview(2, imagePath)
                onExited: homeRoot.endPreview(2)

                onClicked: (mouse) =>
                {
                    if (mouse.button === Qt.RightButton)
                    {
                        homeRoot.detIndex = index
                        itemMenu.popup()
                    }
                    else
                    {
                        app.background.setbgImage(imagePath)
                    }
                }
            }
        }
    }

    // ================= 右键菜单 =================
    Menu
    {
        id: itemMenu
        property string musicName: ""
        property string musicPath: ""
        padding: 6

        background: Rectangle
        {
            implicitWidth: 170
            radius: 16
            color: "#FFFFFF"
            border.color: "#EDF0F7"
            border.width: 1
        }

        ThemedMenuItem
        {
            text: "删除"
            onTriggered:
                {
                    app.playback.stopMusic()
                    if (homeRoot.panelMode === 0)
                        app.library.removeMusic(homeRoot.detIndex)
                    else if (homeRoot.panelMode === 1)
                        app.doubleEarLibrary.removeMusic(homeRoot.detIndex)
                    else
                    {
                        app.background.removeImage(homeRoot.detIndex)
                        app.background.setbgImage()
                    }
                }
            }

            ThemedMenuItem
            {
                text: "添加视频"
                visible: homeRoot.panelMode === 0
                onTriggered:
                {
                    app.playback.Pause()
                    videoDialog.open()
                }
            }

            ThemedMenuItem
            {
                text: "添加歌词"
                visible: homeRoot.panelMode === 0
                onTriggered:
                {
                    app.playback.Pause()
                    lrcDialog.open()
                }
            }

            ThemedMenuItem
            {
                text: "添加封面"
                visible: homeRoot.panelMode === 0
                onTriggered:
                {
                    app.playback.Pause()
                    coverDialog.open()
                }
            }

            ThemedMenuItem
            {
                text: "删除视频"
                visible: homeRoot.panelMode === 0
                onTriggered:
                {
                    app.playback.Pause()
                    app.videoLibrary.removeVideo(itemMenu.musicPath)
                }
            }

            ThemedMenuItem
            {
                text: "检查并处理"
                visible: homeRoot.panelMode === 0
                onTriggered:
                {
                    app.playback.Pause()
                    processDialog.musicPath = itemMenu.musicPath
                    processDialog.open()
                }
            }
    }

    // ================= 文件 / 颜色对话框 =================
    FileDialog
    {
        id: videoDialog
        title: "选择视频"
        nameFilters: ["Video Files (*.mp4 *.mkv *.avi)"]
        onAccepted: app.videoLibrary.addVideo(currentFile, itemMenu.musicName)
    }

    FileDialog
    {
        id: imageDialog
        title: "选择背景图片"
        nameFilters: ["image Files (*.jpg *.png)"]
        onAccepted: app.background.addbgImage(currentFile)
    }

    FileDialog
    {
        id: musicDialog
        title: "选择音乐"
        nameFilters: ["Audio Files (*.mp3 *.wav *.flac)"]
        onAccepted: app.library.addMusic(currentFile)
    }

    FileDialog
    {
        id: binauralDialog
        nameFilters: ["Audio Files (*.mp3 *.wav *.flac)"]
        fileMode: FileDialog.OpenFile
        property string leftPath: ""
        property string leftName: ""
        property bool reselect: false
        title: leftPath === "" ? "① 选择左耳音乐" : "② 选择右耳音乐（左耳：" + leftName + "）"

        function toLocalPath(u)
        {
            var s = u.toString()
            if (s.indexOf("file:///") === 0)
                s = s.substring(8)
            else if (s.indexOf("file://") === 0)
                s = s.substring(7)
            try { s = decodeURIComponent(s) } catch (e) {}
            return s.toLowerCase()
        }

        function shortName(u)
        {
            var s = u.toString()
            var i = Math.max(s.lastIndexOf("/"), s.lastIndexOf("\\"))
            if (i >= 0)
                s = s.substring(i + 1)
            try { s = decodeURIComponent(s) } catch (e) {}
            return s
        }

        onAccepted:
        {
            if (currentFile.toString().length === 0)
                return

            if (leftPath === "")
            {
                leftPath = currentFile.toString()
                leftName = shortName(currentFile)
                Qt.callLater(binauralDialog.open)
                return
            }

            if (toLocalPath(currentFile) === toLocalPath(leftPath))
            {
                reselect = true
                repeatDialog.text = "左右耳不能选择同一首音乐"
                repeatDialog.open()
                return
            }

            app.tasks.playDimensionalMusic(leftPath, currentFile.toString())
            leftPath = ""
            leftName = ""
        }
    }

    FileDialog
    {
        id: lrcDialog
        title: "选择歌词文件"
        nameFilters: ["LRC歌词 (*.lrc)", "QRC歌词 (*.qrc)", "KRC歌词 (*.krc)"]
        onAccepted: app.library.addMusicLrc(currentFile, itemMenu.musicName)
    }

    FileDialog
    {
        id: coverDialog
        title: "选择封面文件"
        nameFilters: ["jpg (*.jpg)", "png (*.png)"]
        onAccepted: app.library.addMusicCover(currentFile, itemMenu.musicPath)
    }

    FileDialog
    {
        id: modelDialog
        title: "选择模型(onnx)文件"
        nameFilters: ["onnx(*.onnx)"]
        onAccepted: app.modelManager.replaceModel(currentFile)
    }

    MessageDialog
    {
        id: repeatDialog
        title: "提示"
        text: ""

        onAccepted:
        {
            if (binauralDialog.reselect)
            {
                binauralDialog.reselect = false
                Qt.callLater(binauralDialog.open)
            }
        }
    }

    MessageDialog
    {
        id: processDialog
        title: "检查并处理"
        property string musicPath: ""
        text: "将检查该歌曲并生成缺失的处理产物：\n· 环绕\n· 人声 / 伴奏\n\n已存在的不会重做，现在开始？"
        buttons: MessageDialog.Yes | MessageDialog.No
        onAccepted: app.tasks.checkFile(processDialog.musicPath)
    }

    Connections
    {
        target: app.videoLibrary

        function onAddVideoFailed(msg)
        {
            repeatDialog.text = msg
            repeatDialog.open()
        }
    }

    ColorDialog
    {
        id: lrcColorDialog
        title: "选择歌词颜色"
        onAccepted: app.ui.lrcColor = selectedColor.toString()
    }

    ColorDialog
    {
        id: spectrumColorDialog
        title: "选择频谱颜色"
        onAccepted: app.ui.spectrumColor = selectedColor.toString()
    }

    DropArea
    {
        anchors.fill: parent
        keys: ["text/uri-list"]
        visible: false

        onDropped:
        {
            var urls = drop.urls
            for (var i = 0; i < urls.length; ++i)
            {
                var path = urls[i].toString()
                if (path.startsWith("file:///"))
                    path = path.substring(8)
                var ext = path.split(".").pop().toLowerCase()
                homeRoot.handleFile(path, ext)
            }
        }
    }
}
