#pragma once
#include <QObject>
#include <QString>
#include <QThread>
#include <string>

class AudioSeparator;

class AudioTaskService : public QObject
{
	Q_OBJECT

	Q_PROPERTY(QString taskName
		READ getTaskname
		NOTIFY taskNameChanged)

	Q_PROPERTY(int progress
		READ getProgress
		NOTIFY progressChanged)

public:
	explicit AudioTaskService(const QString& onnxPath = "", QObject* parent = nullptr);
	~AudioTaskService();

	Q_INVOKABLE void checkFile(const QString& file);
	Q_INVOKABLE void playDimensionalMusic(const QString& l, const QString& r);

	void processNewMusic(const QString& filePath);
	void cancelIfProcessing(const QString& baseName);

	QString getTaskname() const { return m_taskName; }
	int getProgress() const { return m_process; }

signals:
	void taskNameChanged();
	void progressChanged();
	void startSurrounding(const QString& path);
	void startOnnx(const std::string& path);
	void startDouble(const QString& leftPath, const QString& rightPath,
		const QString& Lname, const QString& Rname);
	void doubleEarTracks(const QString& leftPath, const QString& rightPath,
		const QString& Lname, const QString& Rname);

private slots:
	void setProcess(int value);
	void setTaskname(QString path);

private:
	AudioSeparator* as = nullptr;
	AudioSeparator* asSurrounding = nullptr;
	QThread* thread1 = nullptr;
	QThread* thread2 = nullptr;

	QString m_taskName = "";
	int m_process = 0;
};
