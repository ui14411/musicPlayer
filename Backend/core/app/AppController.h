#pragma once
#include <QObject>
#include <QString>

#include "Backend/load/music/LoadlocalMusic.h"
#include "Backend/load/video/LoadlocalVideo.h"
#include "Backend/play/music/PlayMusic.h"
#include "Backend/load/double_ear/DoubleEar.h"
#include "Backend/load/image/LoadImage.h"
#include "Backend/play/double_ear/PlayDouble.h"
#include "Backend/audio/analyzer/AudioAnalyzerProxy.h"
#include "Backend/audio/tasks/AudioTaskService.h"
#include "Backend/load/model/ModelManager.h"
#include "Backend/core/settings/SettingsStore.h"
#include "Backend/core/ui/UiState.h"
#include "Backend/web/cover/WebgetCover.h"

class AppController : public QObject
{
	Q_OBJECT

	Q_PROPERTY(loadlocalMusic* library READ library CONSTANT)
	Q_PROPERTY(loadlocalVideo* videoLibrary READ videoLibrary CONSTANT)
	Q_PROPERTY(PlayMusic* playback READ playback CONSTANT)
	Q_PROPERTY(DoubleEar* doubleEarLibrary READ doubleEarLibrary CONSTANT)
	Q_PROPERTY(LoadbgImage* background READ background CONSTANT)
	Q_PROPERTY(PlayDouble* doublePlayer READ doublePlayer CONSTANT)
	Q_PROPERTY(AudioTaskService* tasks READ tasks CONSTANT)
	Q_PROPERTY(UiState* ui READ ui CONSTANT)
	Q_PROPERTY(ModelManager* modelManager READ modelManager CONSTANT)
	Q_PROPERTY(AudioAnalyzerProxy* analyzer READ analyzer CONSTANT)

public:
	explicit AppController(QObject* parent = nullptr);
	~AppController();

	Q_INVOKABLE void start();

	loadlocalMusic* library() { return &m_library; }
	loadlocalVideo* videoLibrary() { return &m_videoLibrary; }
	PlayMusic* playback() { return &m_playback; }
	DoubleEar* doubleEarLibrary() { return &m_doubleEarLibrary; }
	LoadbgImage* background() { return &m_background; }
	PlayDouble* doublePlayer() { return &m_doublePlayer; }
	AudioTaskService* tasks() { return &m_tasks; }
	UiState* ui() { return &m_ui; }
	ModelManager* modelManager() { return &m_modelManager; }
	AudioAnalyzerProxy* analyzer() { return &m_analyzer; }

private:
	static QString ensureDir(const QString& name);

	QString m_musicPath;
	QString m_videoPath;
	QString m_doubleEarPath;
	QString m_bgPath;

	ModelManager m_modelManager;
	SettingsStore m_settings;
	WebgetCover m_fetcher;
	AudioTaskService m_tasks;
	UiState m_ui;
	PlayMusic m_playback;
	loadlocalMusic m_library;
	loadlocalVideo m_videoLibrary;
	DoubleEar m_doubleEarLibrary;
	LoadbgImage m_background;
	PlayDouble m_doublePlayer;
	AudioAnalyzerProxy m_analyzer;
};
