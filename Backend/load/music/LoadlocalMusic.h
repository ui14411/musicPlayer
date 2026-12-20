#pragma once
#include <QAbstractListModel>
#include <QVariantMap>
#include <QList>

class loadlocalMusic : public QAbstractListModel
{
	Q_OBJECT

public:
	explicit loadlocalMusic(QObject* parent = nullptr, QString _path = " ");

public:
	enum MusicRoles
	{
		MusicNameRole = Qt::UserRole + 1,
		MusicPathRole,
		MusicSingerRole,
		MusicCoverRole
	};

	Q_INVOKABLE void loadMusiclist();
	Q_INVOKABLE void removeMusic(int row);
	Q_INVOKABLE void addMusic(const QString& musicPath);
	Q_INVOKABLE void addMusicLrc(const QString& musicLrcPath, const QString& musicName);
	Q_INVOKABLE void addMusicCover(const QString& musicLrcPath, const QString& musicName);

public:
	int rowCount(const QModelIndex& parent = QModelIndex()) const override;
	QVariant data(const QModelIndex& index, int role) const override;
	QHash<int, QByteArray> roleNames() const override;
	void getMusicinfo_loadmusicList(int row, const QString& path);

	QString findFile(const QString& folder, const QString& baseName);

signals:
	void musicAdded(const QString& filePath, const QString& title, const QString& artist, double durationSec);
	void musicAboutToRemove(const QString& baseName);
	void musicCoverChanged(QString musicPath);
	void musicLrcChanged(QString musicPath);

private:
	QList<QVariantMap> musiclist;

	QString path = "";
	QString musicName = "";
	QString musicSinger = "";
};
