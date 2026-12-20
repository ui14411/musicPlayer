#include "Backend/audio/tasks/AudioTaskService.h"
#include "Backend/audio/separator/AudioSeparator.h"

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QUrl>

namespace
{
	QString findFile(const QString& folder, const QString& baseName)
	{
		QDir dir(folder);
		QStringList files = dir.entryList(QStringList(baseName + ".*"), QDir::Files);
		if (files.isEmpty())
			return "";
		return dir.absoluteFilePath(files.first());
	}
}

AudioTaskService::AudioTaskService(const QString& onnxPath, QObject* parent)
	: QObject(parent)
{
	as = new AudioSeparator();
	asSurrounding = new AudioSeparator();

	thread1 = new QThread(this);
	thread2 = new QThread(this);

	as->moveToThread(thread1);
	asSurrounding->moveToThread(thread2);

	connect(thread1, &QThread::finished, as, &QObject::deleteLater);
	connect(thread2, &QThread::finished, asSurrounding, &QObject::deleteLater);

	thread1->start();
	thread2->start();

	if (!onnxPath.isEmpty())
	{
		AudioSeparator* sep = as;
		QMetaObject::invokeMethod(sep, [sep, onnxPath]() { sep->loadModel(onnxPath.toStdString()); }, Qt::QueuedConnection);
	}
	connect(this, &AudioTaskService::startOnnx, as, &AudioSeparator::separate, Qt::QueuedConnection);
	connect(this, &AudioTaskService::startSurrounding, asSurrounding, &AudioSeparator::Surrounding, Qt::QueuedConnection);
	connect(as, &AudioSeparator::sendtaskName, this, &AudioTaskService::setTaskname);
	connect(as, &AudioSeparator::separateProgress, this, &AudioTaskService::setProcess);
	connect(this, &AudioTaskService::startDouble, asSurrounding, &AudioSeparator::doubleEarListening, Qt::QueuedConnection);
}

AudioTaskService::~AudioTaskService()
{
	if (as)
		as->cancelTask();
	if (asSurrounding)
		asSurrounding->cancelTask();

	if (thread1)
	{
		thread1->quit();
		thread1->wait();
	}
	if (thread2)
	{
		thread2->quit();
		thread2->wait();
	}
}

void AudioTaskService::processNewMusic(const QString& filePath)
{
	emit startSurrounding(filePath);
	emit startOnnx(filePath.toStdString());
}

void AudioTaskService::cancelIfProcessing(const QString& baseName)
{
	if (baseName == m_taskName)
	{
		as->cancelTask();
		asSurrounding->cancelTask();
	}
}

void AudioTaskService::checkFile(const QString& file)
{
	QFileInfo fileInfo(file);
	QString name = fileInfo.completeBaseName();
	QString base = QCoreApplication::applicationDirPath() + "/";
	if (findFile(base + "surrounding/", name).isEmpty())
		emit startSurrounding(file);
	if (findFile(base + "pureHumanVoice/", name).isEmpty() || findFile(base + "pureAccompaniment/", name).isEmpty())
		emit startOnnx(file.toStdString());
}

void AudioTaskService::playDimensionalMusic(const QString& l, const QString& r)
{
	QString leftMusic = QUrl(l).toLocalFile();
	QString rightMusic = QUrl(r).toLocalFile();

	QFileInfo Lname(leftMusic);
	QFileInfo Rname(rightMusic);

	QStringList Lparts = Lname.baseName().split(" - ");
	QString LmusicName;
	if (Lparts.size() == 2)
		LmusicName = Lparts[1];
	else
		LmusicName = Lname.baseName();

	QStringList Rparts = Rname.baseName().split(" - ");
	QString RmusicName;
	if (Rparts.size() == 2)
		RmusicName = Rparts[1];
	else
		RmusicName = Rname.baseName();

	emit startDouble(leftMusic, rightMusic, LmusicName, RmusicName);
	emit doubleEarTracks(leftMusic, rightMusic, LmusicName, RmusicName);
}

void AudioTaskService::setTaskname(QString path)
{
	m_taskName = path;
	emit taskNameChanged();
}

void AudioTaskService::setProcess(int value)
{
	m_process = value;
	emit progressChanged();
}
