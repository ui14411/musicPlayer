import QtQuick
import QtQuick.Controls
import ariaplayer

// 统一风格的下拉菜单项（白底圆角菜单）
MenuItem
{
    id: root

    height: 36
    implicitWidth: 196

    background: Rectangle
    {
        radius: 10
        color: root.highlighted ? "#F3F5FB" : "transparent"
    }

    contentItem: Text
    {
        leftPadding: 12
        verticalAlignment: Text.AlignVCenter
        text: root.text
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: Theme.text2
    }
}
