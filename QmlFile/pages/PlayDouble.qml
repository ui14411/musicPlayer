import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import ariaplayer

// 双耳分听页：左右两张独立卡片
Item
{
    id: dblRoot
    objectName: "doublePage"

    property var stack: null
    property int lIdx: -1
    property int rIdx: -1

    Component.onCompleted:
    {
        if (!stack)
            stack = StackView.view
        syncL()
        syncR()
    }

    function calcIdx(pos, list)
    {
        if (!list || list.length === 0)
            return -1
        for (var i = 0; i < list.length; i++)
        {
            if (i === list.length - 1)
                return i
            if (pos >= list[i].time && pos < list[i + 1].time)
                return i
        }
        return -1
    }

    function syncL() { lIdx = calcIdx(app.doublePlayer.leftPosition, app.doublePlayer.leftLrc) }
    function syncR() { rIdx = calcIdx(app.doublePlayer.rightPosition, app.doublePlayer.rightLrc) }

    Connections
    {
        target: app.doublePlayer

        function onLeftPosChanged() { dblRoot.syncL() }
        function onLeftLrcChanged() { dblRoot.syncL() }
        function onRightPosChanged() { dblRoot.syncR() }
        function onRightLrcChanged() { dblRoot.syncR() }
    }

    // ================= 顶栏 =================
    Item
    {
        id: topBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
        height: 54

        DropShadow
        {
            anchors.fill: topBg
            source: topBg
            radius: 24
            samples: 25
            color: "#1A606E96"
            verticalOffset: 8
            cached: true
        }

        Rectangle
        {
            id: topBg
            anchors.fill: parent
            radius: 22
            color: Theme.panel
            border.color: "#FFFFFF"
            border.width: 1
        }

        Rectangle
        {
            id: backBtn
            x: 14
            height: 34
            radius: 17
            width: backTxt.width + 32
            anchors.verticalCenter: parent.verticalCenter
            color: backMouse.containsMouse ? "#FFFFFF" : "#DBFFFFFF"
            border.color: "#FFFFFF"
            border.width: 1

            Text
            {
                id: backTxt
                anchors.centerIn: parent
                text: "← 返回"
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: backMouse.containsMouse ? Theme.text : "#4A5164"
            }

            MouseArea
            {
                id: backMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked:
                {
                    if (dblRoot.stack)
                        dblRoot.stack.pop()
                }
            }
        }

        Text
        {
            anchors.left: backBtn.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "双耳分听"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.bold: true
            color: Theme.text
        }
    }

    // ================= 左右两张卡片 =================
    Item
    {
        id: gridWrap
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.bottom: noteText.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 10
        anchors.bottomMargin: 4

        Row
        {
            anchors.fill: parent
            spacing: 12

            // 左耳
            EarCard
            {
                width: (gridWrap.width - 12) / 2
                height: gridWrap.height
                ghostChar: "L"
                badgeText: "L / 左耳"
                accent: Theme.red
                accentSoft: "#1FF05A5A"
                name: app.doublePlayer.leftMusicName
                cover: app.doublePlayer.leftCover
                pos: app.doublePlayer.leftPosition
                dur: app.doublePlayer.leftMusicDuration
                playing: app.doublePlayer.leftPlaying
                volume: app.doublePlayer.leftVolume
                lrc: app.doublePlayer.leftLrc
                activeIdx: dblRoot.lIdx
                onToggled: app.doublePlayer.leftPlaying ? app.doublePlayer.stopLeftMusic() : app.doublePlayer.playLeft()
                onSought: (v) => app.doublePlayer.setLeftPos(v)
                onVolumeMoved: (v) => app.doublePlayer.setLeftVolume(v)
            }

            // 右耳
            EarCard
            {
                width: (gridWrap.width - 12) / 2
                height: gridWrap.height
                ghostChar: "R"
                badgeText: "R / 右耳"
                accent: Theme.blue
                accentSoft: "#1F5B9BFF"
                name: app.doublePlayer.rightMusicName
                cover: app.doublePlayer.rightCover
                pos: app.doublePlayer.rightPosition
                dur: app.doublePlayer.rightMusicDuration
                playing: app.doublePlayer.rightPlaying
                volume: app.doublePlayer.rightVolume
                lrc: app.doublePlayer.rightLrc
                activeIdx: dblRoot.rIdx
                onToggled: app.doublePlayer.rightPlaying ? app.doublePlayer.stopRightMusic() : app.doublePlayer.playRight()
                onSought: (v) => app.doublePlayer.setRightPos(v)
                onVolumeMoved: (v) => app.doublePlayer.setRightVolume(v)
            }
        }
    }

    Text
    {
        id: noteText
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        text: "双耳 = 一个列表条目（左右耳两首），每侧进度独立"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: Theme.text3
    }
}
