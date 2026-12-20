import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import ariaplayer

Window
{
    id: win
    visible: true
    width: 1280
    height: 720
    minimumWidth: 1120
    minimumHeight: 640
    title: "AriaPlayer"
    color: "#E6EBF5"

    // ---- 背景：渐变底 + 两团柔光 ----
    Rectangle
    {
        anchors.fill: parent
        gradient: Gradient
        {
            GradientStop { position: 0.0; color: "#F3F6FC" }
            GradientStop { position: 0.56; color: "#EEF2FA" }
            GradientStop { position: 1.0; color: "#F7F1F7" }
        }
    }

    Canvas
    {
        id: blobs
        anchors.fill: parent
        onPaint:
        {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var r = Math.max(width, height) * 0.52
            var g1 = ctx.createRadialGradient(width * 0.10, height * 0.06, 0, width * 0.10, height * 0.06, r)
            g1.addColorStop(0, "rgba(253,238,240,0.95)")
            g1.addColorStop(0.9, "rgba(253,238,240,0)")
            ctx.fillStyle = g1
            ctx.fillRect(0, 0, width, height)
            var g2 = ctx.createRadialGradient(width * 0.94, height * 0.10, 0, width * 0.94, height * 0.10, r)
            g2.addColorStop(0, "rgba(229,239,255,0.95)")
            g2.addColorStop(0.9, "rgba(229,239,255,0)")
            ctx.fillStyle = g2
            ctx.fillRect(0, 0, width, height)
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    // 用户背景图：整窗铺满；"背景"滑条（app.ui.transprant）控制其上白色遮罩的浓度（0 = 完全露出，1 = 完全遮住）
    Image
    {
        id: bgImage
        anchors.fill: parent
        source: Theme.url(app.background.bgPath)
        fillMode: Image.PreserveAspectCrop
        visible: source != ""
        asynchronous: true
    }

    Rectangle
    {
        anchors.fill: parent
        visible: bgImage.visible
        color: "#FFFFFF"
        opacity: Math.max(0, Math.min(1, app.ui.transprant))
    }

    // ---- 页面栈（底部给播放条留 94px）----
    StackView
    {
        id: stack
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 94

        initialItem: Home
        {
            stack: stack
        }
    }

    // ---- 全局播放条 ----
    PlayerBar
    {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.bottomMargin: 12
        height: 72
        stack: stack
    }

    Connections
    {
        target: app.playback

        function onPatternFileMissing()
        {
            missingFileDialog.open()
        }
    }

    MessageDialog
    {
        id: missingFileDialog
        title: "提示"
        text: "未找到文件，请右键歌曲列表对应歌曲检查文件完整性。"
    }
}
