cmake_minimum_required(VERSION 3.16)
project(AriaPlayer LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

include(qt.cmake)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(KISSFFT_PKGCONFIG OFF CACHE BOOL "" FORCE)
set(KISSFFT_TEST OFF CACHE BOOL "" FORCE)
set(KISSFFT_TOOLS OFF CACHE BOOL "" FORCE)

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Core)
find_package(Qt${QT_VERSION_MAJOR}
    COMPONENTS
        Quick
        Multimedia
)
qt_standard_project_setup()

set(PROJECT_SOURCES
    main.cpp

    Backend/core/app/AppController.h
    Backend/core/app/AppController.cpp

    Backend/core/metadata/MusicMetadataReader.h
    Backend/core/metadata/MusicMetadataReader.cpp


    Backend/core/settings/SettingsStore.h
    Backend/core/settings/SettingsStore.cpp


    Backend/core/ui/UiState.h
    Backend/core/ui/UiState.cpp

    Backend/load/model/ModelManager.h
    Backend/load/model/ModelManager.cpp

    Backend/load/music/LoadlocalMusic.h
    Backend/load/music/LoadlocalMusic.cpp

    Backend/load/video/LoadlocalVideo.h
    Backend/load/video/LoadlocalVideo.cpp

    Backend/load/image/LoadImage.h
    Backend/load/image/LoadImage.cpp

    Backend/load/double_ear/DoubleEar.h
    Backend/load/double_ear/DoubleEar.cpp

    Backend/play/music/PlayMusic.h
    Backend/play/music/PlayMusic.cpp

    Backend/play/double_ear/PlayDouble.h
    Backend/play/double_ear/PlayDouble.cpp

    Backend/audio/separator/AudioSeparator.h
    Backend/audio/separator/AudioSeparator.cpp


    Backend/audio/tasks/AudioTaskService.h
    Backend/audio/tasks/AudioTaskService.cpp

    Backend/audio/analyzer/AudioAnalyzer.h
    Backend/audio/analyzer/AudioAnalyzer.cpp

    Backend/audio/analyzer/AudioAnalyzerProxy.h
    Backend/audio/analyzer/AudioAnalyzerProxy.cpp

    Backend/web/cover/WebgetCover.h
    Backend/web/cover/WebgetCover.cpp
)

if(QT_VERSION VERSION_LESS 5.15)
    qt5_add_resources(PROJECT_SOURCES qml.qrc)
elseif(QT_VERSION VERSION_LESS 6.2)
    qt_add_resources(PROJECT_SOURCES qml.qrc)
endif()

qt_add_executable(${PROJECT_NAME} ${PROJECT_SOURCES})

if(QT_VERSION VERSION_GREATER_EQUAL 6.2)
    # Theme.qml 是单例（浅色圆润版 · 单套固定界面的唯一配色/字体数据源）
    set_source_files_properties(QmlFile/theme/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

    qt_add_qml_module(${PROJECT_NAME}
        URI ariaplayer
        VERSION 1.0
        RESOURCE_PREFIX "/qt/qml/"
        QML_FILES
            QmlFile/main.qml
            QmlFile/pages/Home.qml
            QmlFile/pages/Play.qml
            QmlFile/pages/PlayDouble.qml
            QmlFile/components/PlayerBar.qml
            QmlFile/theme/Theme.qml
            QmlFile/components/Icon.qml
            QmlFile/components/Cover.qml
            QmlFile/components/EqBars.qml
            QmlFile/components/AppSlider.qml
            QmlFile/components/EarCard.qml
            QmlFile/components/ThemedMenuItem.qml
        RESOURCES
            QmlFile/assets/icons/i-moon.svg
            QmlFile/assets/icons/i-search.svg
            QmlFile/assets/icons/i-back.svg
            QmlFile/assets/icons/i-fwd.svg
            QmlFile/assets/icons/i-sliders.svg
            QmlFile/assets/icons/i-chevron.svg
            QmlFile/assets/icons/i-layers.svg
            QmlFile/assets/icons/i-sequential.svg
            QmlFile/assets/icons/i-prev.svg
            QmlFile/assets/icons/i-next.svg
            QmlFile/assets/icons/i-play.svg
            QmlFile/assets/icons/i-pause.svg
            QmlFile/assets/icons/i-volume.svg
            QmlFile/assets/icons/i-clock.svg
            QmlFile/assets/icons/i-image.svg
            QmlFile/assets/icons/i-music.svg
            QmlFile/assets/icons/i-binaural.svg
    )
endif()

set_target_properties(${PROJECT_NAME}
    PROPERTIES
        WIN32_EXECUTABLE TRUE
)

add_subdirectory(kissFFT/kissfft-131.2.0)

target_link_libraries(${PROJECT_NAME}
    PUBLIC
        Qt::Quick
        Qt::Multimedia
        kissfft::kissfft
)

if(Qt6_FOUND)
    qt_import_qml_plugins(${PROJECT_NAME})
endif()

# ���� FFmpeg ·��
set(FFMPEG_DIR ${CMAKE_SOURCE_DIR}/FFmpeg)
target_include_directories(AriaPlayer PRIVATE 
    ${FFMPEG_DIR}/include
)

target_link_libraries(AriaPlayer PRIVATE
    ${FFMPEG_DIR}/lib/avcodec.lib
    ${FFMPEG_DIR}/lib/avformat.lib
    ${FFMPEG_DIR}/lib/avutil.lib
    ${FFMPEG_DIR}/lib/swresample.lib
)

# ���� ONNX Runtime ·��
set(ONNXRUNTIME_DIR ${CMAKE_SOURCE_DIR}/ONNXRuntime)
target_include_directories(AriaPlayer PRIVATE ${ONNXRUNTIME_DIR}/include)
target_link_libraries(AriaPlayer PRIVATE ${ONNXRUNTIME_DIR}/lib/onnxruntime.lib)