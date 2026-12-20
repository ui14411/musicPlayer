import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import ariaplayer

// 全局底部播放条（常驻所有页面）
Item
{
    id: bar
    property var stack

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
            stack.push(Qt.resolvedUrl("../pages/Play.qml"))
            stack.currentItem.stack = stack
            app.playback.playVideo(app.playback.currentMusicName)
        }
    }

    DropShadow
    {
        anchors.fill: bg
        source: bg
        radius: 24
        samples: 25
        color: "#29506292"
        verticalOffset: 10
        cached: true
    }

    Rectangle
    {
        id: bg
        anchors.fill: parent
        radius: 26
        border.color: "#B3FFFFFF"
        border.width: 1
        // 渐变透：上沿几乎透明，向下逐渐凝成半透明白
        gradient: Gradient
        {
            GradientStop { position: 0.0; color: "#26FFFFFF" }
            GradientStop { position: 0.45; color: "#73FFFFFF" }
            GradientStop { position: 1.0; color: "#D9FFFFFF" }
        }
    }

    // ================= 左：曲目信息 =================
    Item
    {
        id: leftBox
        x: 20
        width: 270
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Cover
        {
            id: pbCover
            width: 46
            height: 46
            radius: 12
            anchors.verticalCenter: parent.verticalCenter
            source: app.playback.currentMusicCover
        }

        EqBars
        {
            id: pbEq
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            maxHeight: 14
            running: app.playback.playing
            visible: app.playback.playing
        }

        Column
        {
            anchors.left: pbCover.right
            anchors.leftMargin: 10
            anchors.right: pbEq.visible ? pbEq.left : parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text
            {
                width: parent.width
                text: app.playback.currentMusicName.length > 0 ? app.playback.currentMusicName : "未播放"
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.bold: true
                color: Theme.text
            }

            Text
            {
                width: parent.width
                text: app.playback.currentMusicSinger
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: Theme.text3
            }
        }

        MouseArea
        {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: bar.togglePlayPage()
        }
    }

    // ================= 右：音量 =================
    Item
    {
        id: rightBox
        width: 270
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        height: 40

        Text
        {
            id: volNum
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            horizontalAlignment: Text.AlignRight
            text: Math.round(app.playback.volume * 100) + "%"
            font.family: Theme.monoFont
            font.pixelSize: 10
            color: Theme.faint
        }

        AppSlider
        {
            id: volSlider
            anchors.right: volNum.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 96
            from: 0
            to: 1
            value: app.playback.volume
            accent: Theme.red
            onMoved: (v) => app.playback.volume = v
        }

        Icon
        {
            anchors.right: volSlider.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            name: "volume"
            size: 16
            color: Theme.muted
        }
    }

    // ================= 中：传输控制 + 进度 =================
    Item
    {
        id: centerBox
        anchors.left: leftBox.right
        anchors.leftMargin: 14
        anchors.right: rightBox.left
        anchors.rightMargin: 14
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Row
        {
            id: transportRow
            anchors.horizontalCenter: parent.horizontalCenter
            y: 6
            spacing: 6

            // 播放顺序（点击切换）
            Rectangle
            {
                id: modeBtn
                width: modeRow.width + 20
                height: 32
                radius: 16
                anchors.verticalCenter: parent.verticalCenter
                color: modeMouse.containsMouse ? "#F3F6FC" : "transparent"

                Item
                {
                    id: modeRow
                    anchors.centerIn: parent
                    width: modeIcon.width + 5 + modeText.width
                    height: 16

                    Icon
                    {
                        id: modeIcon
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        name: "sequential"
                        size: 13
                        color: Theme.text2
                    }

                    Text
                    {
                        id: modeText
                        anchors.left: modeIcon.right
                        anchors.leftMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        text: Theme.playModelText(app.playback.playmodel)
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text2
                    }
                }

                MouseArea
                {
                    id: modeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: app.playback.switchModel()
                }
            }

            // 上一曲
            Rectangle
            {
                width: 34
                height: 34
                radius: 17
                anchors.verticalCenter: parent.verticalCenter
                color: prevMouse.containsMouse ? "#F3F6FC" : "transparent"

                Icon
                {
                    anchors.centerIn: parent
                    name: "prev"
                    size: 15
                    color: prevMouse.containsMouse ? Theme.text : Theme.text2
                }

                MouseArea
                {
                    id: prevMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: app.playback.prevMusic()
                }
            }

            // 播放 / 暂停
            Rectangle
            {
                width: 40
                height: 40
                radius: 20
                anchors.verticalCenter: parent.verticalCenter
                color: playMouse.containsMouse ? Theme.redHi : Theme.red

                Icon
                {
                    anchors.centerIn: parent
                    name: app.playback.playing ? "pause" : "play"
                    size: 17
                    color: "#FFFFFF"
                }

                MouseArea
                {
                    id: playMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: app.playback.playing ? app.playback.Pause() : app.playback.Play()
                }
            }

            // 下一曲
            Rectangle
            {
                width: 34
                height: 34
                radius: 17
                anchors.verticalCenter: parent.verticalCenter
                color: nextMouse.containsMouse ? "#F3F6FC" : "transparent"

                Icon
                {
                    anchors.centerIn: parent
                    name: "next"
                    size: 15
                    color: nextMouse.containsMouse ? Theme.text : Theme.text2
                }

                MouseArea
                {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: app.playback.nextMusic()
                }
            }

            // 播放模式（原声 / 人声 / 伴奏 / 环绕）
            Rectangle
            {
                id: patBtn
                width: patRow.width + 20
                height: 32
                radius: 16
                anchors.verticalCenter: parent.verticalCenter
                color: patMouse.containsMouse ? "#F3F6FC" : "transparent"

                Item
                {
                    id: patRow
                    anchors.centerIn: parent
                    width: patText.width + 5 + patChev.width
                    height: 16

                    Text
                    {
                        id: patText
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: Theme.playPatternText(app.playback.playpattern)
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: Theme.text2
                    }

                    Icon
                    {
                        id: patChev
                        anchors.left: patText.right
                        anchors.leftMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron"
                        size: 10
                        color: Theme.faint
                    }
                }

                MouseArea
                {
                    id: patMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: patternMenu.visible ? patternMenu.close() : patternMenu.open()
                }
            }
        }

        // 进度行
        Item
        {
            id: progRow
            width: Math.min(520, parent.width)
            height: 20
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: transportRow.bottom
            anchors.topMargin: 1

            Text
            {
                id: tCur
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                horizontalAlignment: Text.AlignRight
                text: Theme.ms(app.playback.musicPosition)
                font.family: Theme.monoFont
                font.pixelSize: 11
                color: Theme.faint
            }

            Text
            {
                id: tDur
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                horizontalAlignment: Text.AlignLeft
                text: Theme.ms(app.playback.musicDuration)
                font.family: Theme.monoFont
                font.pixelSize: 11
                color: Theme.faint
            }

            AppSlider
            {
                anchors.left: tCur.right
                anchors.leftMargin: 10
                anchors.right: tDur.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                from: 0
                to: Math.max(1, app.playback.musicDuration)
                value: app.playback.musicPosition
                accent: Theme.red
                onMoved: (v) => app.playback.setPosition(v)
            }
        }

        // 播放模式下拉菜单（悬浮在按钮上方）
        Popup
        {
            id: patternMenu
            parent: Overlay.overlay
            x: Math.max(8, Math.min(patBtn.mapToGlobal(0, 0).x, (parent ? parent.width : 1280) - width - 8))
            y: Math.max(8, patBtn.mapToGlobal(0, 0).y - height - 8)
            width: 150
            height: 4 * 36 + 3 * 2 + 12
            padding: 6
            modal: false
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

            background: Rectangle
            {
                radius: 16
                color: "#FFFFFF"
                border.color: "#EDF0F7"
                border.width: 1
            }

            Column
            {
                anchors.fill: parent
                spacing: 2

                Repeater
                {
                    model: ["原声", "人声", "伴奏", "环绕"]

                    Rectangle
                    {
                        width: parent.width
                        height: 36
                        radius: 10
                        property bool hovered: false
                        color: hovered ? "#F3F5FB" : (index === app.playback.playpattern ? "#F2F5FB" : "transparent")

                        Text
                        {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            text: (index === app.playback.playpattern ? "✓ " : "") + modelData
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Theme.text2
                        }

                        MouseArea
                        {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: parent.hovered = true
                            onExited: parent.hovered = false
                            onClicked:
                            {
                                app.playback.playpattern = index
                                patternMenu.close()
                            }
                        }
                    }
                }
            }
        }
    }
}
