# 🎵 AI Music Player

![GitHub stars](https://img.shields.io/github/stars/ui14411/musicPlayer)
![GitHub license](https://img.shields.io/github/license/ui14411/musicPlayer)

[![Qt](https://img.shields.io/badge/Qt-6.7.3-blue.svg)](https://www.qt.io/)
[![C++](https://img.shields.io/badge/C++-17-orange.svg)](https://en.cppreference.com/)
[![ONNX Runtime](https://img.shields.io/badge/ONNX_Runtime-1.18-green.svg)](https://onnxruntime.ai/)

基于 **Qt/QML + C++ + AI 音频处理技术** 开发的多功能音乐播放器。

支持 AI 人声分离、HRTF 三维环绕声、双耳分听、歌词同步、频谱显示等功能。

这是我的第一个大型 C++ 项目。

---

# ✨ 功能特性

## 🎵 基础播放器

- 支持 MP3 / WAV / FLAC 等音频格式
- 本地音乐扫描
- 音乐列表管理
- 播放 / 暂停 / 上一首 / 下一首
- 播放进度控制
- 音量调节


## 🤖 AI 音频处理

### AI 人声分离

基于：

- ONNX Runtime
- UVR-MDX-NET 模型


支持：

- 提取人声
- 提取伴奏


功能流程：

```
Audio
 |
 | FFmpeg Decode
 |
 | STFT
 |
 | ONNX Runtime Inference
 |
 | ISTFT
 |
Output Audio
```


---

## 🎧 HRTF 环绕声

实现：

- 普通立体声转 3D 环绕声
- 空间定位效果
- HRTF 滤波处理


支持生成：

```
Stereo Audio

      ↓

HRTF Processing

      ↓

3D Surround Audio
```


---

## 👂 双耳分听

支持：

- 左耳独立播放
- 右耳独立播放
- 左右声道独立控制
- 双耳不同步播放测试


---

## 🎤 歌词系统

支持：

- LRC歌词解析
- 当前歌词高亮
- 歌词自动匹配


---

## 🖼️ 其他功能

- 专辑封面自动获取
- 频谱可视化
- 自定义背景图片
- 视频背景播放
- 文件拖放导入


---

# 📦 下载运行

推荐直接下载 Release：

[Download Releases](https://github.com/ui14411/musicPlayer/releases)


下载：

```
MusicPlayer_v1.x.x.zip
```


解压后：

```
AriaPlayer.exe
```

直接运行即可。


无需安装：

- Qt
- FFmpeg
- ONNX Runtime

Release 已包含运行环境。


---

# 🔧 从源码编译


## 环境要求


| 工具 | 版本 |
|-|-|
| Qt | 6.7.3 |
| CMake | 3.16+ |
| MSVC | Visual Studio 2022 |
| C++ | C++17 |
| ONNX Runtime | 1.18.0 |


---

# 📚 第三方依赖


## Qt

用于：

- GUI
- QML
- Multimedia


官网：

https://www.qt.io/


许可证：

LGPL


---

## FFmpeg

用于：

- 音频解码
- 音频转换


官网：

https://ffmpeg.org/


许可证：

LGPL


---

## ONNX Runtime

用于：

- AI模型推理


官网：

https://onnxruntime.ai/


许可证：

MIT


---

## KissFFT

用于：

- STFT
- ISTFT


许可证：

BSD-3-Clause


---

# 📁 项目结构


```
musicPlayer/

│
├── Backend/
│   ├── audio/
│   │   ├── analyzer/   # 频谱：AudioAnalyzer / AudioAnalyzerProxy
│   │   ├── separator/  # 人声/伴奏分离、环绕、双耳预处理：AudioSeparator
│   │   └── tasks/      # 任务调度与线程持有：AudioTaskService
│   ├── core/
│   │   ├── app/        # 调度层（持有对象 + 启动 + 接线）：AppController
│   │   ├── metadata/   # 音频元数据读取（FFmpeg）：MusicMetadataReader
│   │   ├── settings/   # 配置读写（setting.ini）：SettingsStore
│   │   └── ui/         # 界面状态（遮罩/歌词色/页签/歌词偏移）：UiState
│   ├── load/
│   │   ├── music/      # 曲库列表：LoadlocalMusic
│   │   ├── video/      # 视频列表：LoadlocalVideo
│   │   ├── image/      # 背景图列表与当前背景：LoadbgImage
│   │   ├── double_ear/ # 双耳条目列表：DoubleEar
│   │   └── model/      # ONNX 模型管理：ModelManager
│   ├── play/
│   │   ├── music/      # 主播放器：PlayMusic
│   │   └── double_ear/ # 双耳播放器：PlayDouble
│   └── web/
│       └── cover/      # 在线抓封面/歌词：WebgetCover
│
├── QmlFile/
│   ├── main.qml        # 窗口入口
│   ├── pages/          # 页面：Home / Play / PlayDouble
│   ├── components/     # 组件：PlayerBar / Cover / Icon / EqBars / AppSlider / EarCard / ThemedMenuItem
│   ├── theme/          # 主题单例：Theme.qml
│   └── assets/icons/   # SVG 图标（i-*.svg）
│
├── FFmpeg/
│   ├── include/        # FFmpeg 头文件
│   └── lib/            # 导入库 *.lib（已入库）
│
├── kissFFT/
│   └── FFT library
│
├── ONNXRuntime/
│   └── include/
│
├── CMakeLists.txt
│
├── main.cpp
│
├── LICENSE
│
└── README.md

```


---

# 🤖 AI模型


AI人声分离功能需要：

```
UVR-MDX-NET-Inst_HQ_3.onnx
```


模型来源：

开源社区提供的 UVR 模型。


本项目：

- 不训练模型
- 不修改模型
- 仅实现模型加载、推理和音频处理流程


模型文件不会上传到 GitHub。


放置位置：

```
musicPlayer/

├── AriaPlayer.exe
│
└── model/
    └── UVR-MDX-NET-Inst_HQ_3.onnx

```


---

# ⚙️ 源码编译


## 1. 准备依赖


### ONNX Runtime


从 Releases 下载：

```
ONNXRuntime_Lib.zip
```


解压覆盖到 `ONNXRuntime/`。其中 `onnxruntime.dll` 是运行时必需；
导入库 `onnxruntime.lib`（约 2 KB）已随仓库提供，解压覆盖即可。


### FFmpeg


头文件 `FFmpeg/include/` 与导入库 `FFmpeg/lib/*.lib` **已随仓库提供，无需下载**。


FFmpeg 的运行时 DLL 体积过大（`avcodec-62.dll` 约 92 MB），不入库。
编译出的程序运行时需要下列 4 个 DLL，放到 `AriaPlayer.exe` 同目录即可：

```
avcodec-62.dll
avformat-62.dll
avutil-60.dll
swresample-6.dll
```


获取方式（任选其一）：

1. 下载 Releases 附件 `FFmpeg_Runtime_DLL.zip`（推荐，版本已锁定）；
2. 下载 FFmpeg **8.1.1 x64 shared 版**（gyan.dev 的 full build），从 `bin/` 下取上述 4 个文件。


> ⚠️ 版本必须匹配：`avcodec` 主版本号为 **62**（即 FFmpeg 8.x）。
> FFmpeg 7.x 提供的是 `avcodec-61.dll`，与本仓库的 `avcodec.lib` 不配套，无法链接或运行。


---

## 2. 配置 CMake


示例：

```bash
mkdir build

cd build


cmake .. ^
-DCMAKE_PREFIX_PATH="C:/Qt/6.7.3/msvc2022_64"

```


---

## 3. 编译


Release:

```bash
cmake --build . --config Release
```


---

# 📝 License


This project is licensed under the MIT License.


See:

```
LICENSE
```


---

# 🤝 Contributing


欢迎提交 Issue 和 Pull Request。


流程：

1. Fork 项目

2. 创建分支


```bash
git checkout -b feature/new-feature
```


3. 提交修改


```bash
git commit -m "Add new feature"
```


4. Push


```bash
git push origin feature/new-feature
```


5. 创建 Pull Request


---

# 👤 Author


GitHub:

https://github.com/ui14411


Email:

497476530 [at] qq.com


---

如果这个项目对你有帮助，欢迎 Star ⭐

