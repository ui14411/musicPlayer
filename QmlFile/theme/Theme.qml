pragma Singleton
import QtQuick

// 新 UI（浅色圆润版）单套主题的唯一数据源：只放配色 / 字体 / 工具函数，不放布局
QtObject
{
    // ---- 配色（来自 aria-mockup/style.css）----
    readonly property color bg: "#EEF2FA"
    readonly property color panel: "transparent"
    readonly property color panelSolid: "#66FFFFFF"
    readonly property color panelSoft: "#F7F9FD"
    readonly property color panelTint: "#F2F5FB"

    readonly property color line: "#E8EBF3"
    readonly property color lineSoft: "#F0F2F8"

    readonly property color red: "#F05A5A"
    readonly property color redHi: "#FF6D6D"
    readonly property color redSoft: "#FDECEC"
    readonly property color blue: "#5B9BFF"
    readonly property color blueSoft: "#EAF2FF"

    readonly property color text: "#2A2E3A"
    readonly property color text2: "#5F6678"
    readonly property color text3: "#8B93A6"
    readonly property color text4: "#B4BBCA"
    readonly property color textRow: "#343948"
    readonly property color muted: "#7E8699"
    readonly property color faint: "#9AA2B5"
    readonly property color track: "#E4E8F2"
    readonly property color iconGray: "#8E96AA"

    // ---- 字体 ----
    readonly property string uiFont: "Microsoft YaHei UI"
    readonly property string latinFont: "Georgia"
    readonly property string monoFont: "Consolas"

    // 默认封面（用户提供图片后填路径，如 "qrc:/default_cover.png"；空 = 显示灰底 + 音符占位）
    readonly property string defaultCover: ""

    // ---- 工具函数 ----
    function url(u)
    {
        var s = (u === undefined || u === null) ? "" : u.toString()
        if (s.length === 0)
            return ""
        if (s.indexOf("file:") === 0 || s.indexOf("qrc:") === 0 || s.indexOf("http") === 0)
            return s
        return "file:///" + s
    }

    function cover(u)
    {
        var s = url(u)
        return s.length > 0 ? s : defaultCover
    }

    function iconUrl(name)
    {
        return Qt.resolvedUrl("../assets/icons/i-" + name + ".svg")
    }

    function ms(v)
    {
        var t = Math.max(0, Math.round(v / 1000))
        var m = Math.floor(t / 60)
        var s = t % 60
        return (m < 10 ? "0" + m : "" + m) + ":" + (s < 10 ? "0" + s : "" + s)
    }

    function pad2(n)
    {
        return n < 10 ? "0" + n : "" + n
    }

    function offsetText(v)
    {
        var s = v / 1000
        return (s >= 0 ? "+" : "") + s.toFixed(1) + "s"
    }

    function basename(p)
    {
        var s = (p === undefined || p === null) ? "" : p.toString()
        var i = Math.max(s.lastIndexOf("/"), s.lastIndexOf("\\"))
        if (i >= 0)
            s = s.substring(i + 1)
        try { s = decodeURIComponent(s) } catch (e) {}
        return s
    }

    function playModelText(v)
    {
        if (v === 2) return "顺序播放"
        if (v === 1) return "随机播放"
        return "单曲循环"
    }

    function playPatternText(v)
    {
        if (v === 1) return "人声"
        if (v === 2) return "伴奏"
        if (v === 3) return "环绕"
        return "原声"
    }
}
