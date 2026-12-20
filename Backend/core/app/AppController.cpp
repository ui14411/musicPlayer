#include "Backend/core/app/AppController.h"

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>

AppController::AppController(QObject* parent)
	: QObject(parent)
	, m_musicPath(ensureDir("music"))
	, m_videoPath(ensureDir("video"))
	, m_doubleEarPath(ensureDir("[double]music"))
	, m_bgPath(ensureDir("Image"))
	, m_modelManager()
	, m_settings()
	, m_fetcher()
	, m_tasks(m_modelManager.onnxPath())
	, m_ui(&m_settings)
	, m_playback(nullptr, m_musicPath, &m_settings)
	, m_library(nullptr, m_musicPath)
	, m_videoLibrary()
	, m_doubleEarLibrary(nullptr, m_doubleEarPath)
	, m_background(nullptr, m_bgPath, &m_settings)
	, m_doublePlayer(nullptr)
	, m_analyzer()
{
	connect(&m_playback, &PlayMusic::musicAnalyzerChanged, &m_analyzer, &AudioAnalyzerProxy::loadMusic);
	connect(&m_playback, &PlayMusic::analyzerPositionChanged, &m_analyzer, &AudioAnalyzerProxy::analyzePosition);
	connect(&m_library, &loadlocalMusic::musicCoverChanged, this, [this](const QString& musicPath) {
		if (m_playback.getCurrentMusicName() == QFileInfo(musicPath).completeBaseName()) {
			m_playback.setCurrentMusicInfo();
		}
	});
	connect(&m_library, &loadlocalMusic::musicLrcChanged, &m_playback, &PlayMusic::setMusicLrc);
	connect(&m_library, &loadlocalMusic::musicAdded, this,
		[this](const QString& filePath, const QString& title, const QString& artist, double durationSec) {
			m_tasks.processNewMusic(filePath);
			m_fetcher.searchMusicInfo(title, artist, durationSec);
		});
	connect(&m_library, &loadlocalMusic::musicAboutToRemove, &m_tasks, &AudioTaskService::cancelIfProcessing);
	connect(&m_tasks, &AudioTaskService::doubleEarTracks, this,
		[this](const QString& leftPath, const QString& rightPath, const QString& Lname, const QString& Rname) {
			m_fetcher.fetchTrackInfo(leftPath, Lname);
			m_fetcher.fetchTrackInfo(rightPath, Rname);
		});
}

AppController::~AppController()
{
}

QString AppController::ensureDir(const QString& name)
{
	QString path = QCoreApplication::applicationDirPath() + "/" + name;
	QDir().mkpath(path);
	return path;
}

void AppController::start()
{
	m_videoLibrary.loadVideoList(m_videoPath);
	m_playback.setMusiclist();
	m_library.loadMusiclist();
	m_doubleEarLibrary.loadMusiclist();
	m_background.loadImagelist();
}
