#include "Backend/load/music/LoadlocalMusic.h"

#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QFileSystemWatcher>
#include <QCoreApplication>
#include <QDebug>
#include <iostream>

#include "Backend/core/metadata/MusicMetadataReader.h"

loadlocalMusic::loadlocalMusic(QObject* parent,QString _path)
	: QAbstractListModel(parent),path(_path)
{
		QFileSystemWatcher* coverWatcher = new QFileSystemWatcher(this);
	QString coverDir = QCoreApplication::applicationDirPath() + "/cover/";
	QDir().mkpath(coverDir);
	coverWatcher->addPath(coverDir);

	connect(coverWatcher, &QFileSystemWatcher::directoryChanged, this, [this](const QString& path) {

		// 遍历列表，更新每个歌曲的封面路径（带时间戳）
		for (int i = 0; i < musiclist.size(); ++i) {
			QString musicName = musiclist[i]["musicName"].toString();
			QString coverPath = QCoreApplication::applicationDirPath() + "/cover/" + musicName + ".jpg";

			// 检查文件是否存在，如果存在则添加时间戳
			QFileInfo info(coverPath);
			QString newCover;
			if (info.exists()) {
				qint64 lastModified = info.lastModified().toMSecsSinceEpoch();
				newCover = QUrl::fromLocalFile(coverPath).toString() + "?t=" + QString::number(lastModified);
			}

			if (musiclist[i]["musicCover"].toString() != newCover) {
				musiclist[i]["musicCover"] = newCover;
				// 通知 UI 更新
				QModelIndex idx = index(i, 0);
				emit dataChanged(idx, idx, { MusicCoverRole });
			}
		}
		});

	QFileSystemWatcher* listWatcher = new QFileSystemWatcher(this);
	QString listDir = QCoreApplication::applicationDirPath() + "/music/";
	QDir().mkpath(listDir);
	listWatcher->addPath(listDir);
	connect(listWatcher, &QFileSystemWatcher::directoryChanged, this, [this](const QString& path) {
		loadMusiclist();
		});
}

void loadlocalMusic::loadMusiclist()
{
	musiclist.clear();

	beginResetModel();

	QDir dir(path);

	QStringList fileiter;
	fileiter << "*.mp3" << "*.wav" << "*.flac";

	QFileInfoList filelist = dir.entryInfoList(fileiter, QDir::Files);

	for (auto& list : filelist)
	{
		//こぴ - 白昼梦
		QString musicInfo = list.baseName();

		if (musicName == "" || musicSinger == "")
		{
			QStringList parts = musicInfo.split(" - ");

			if (parts.size() == 2)
			{
				musicName = musicInfo.split(" - ")[1];
				musicSinger = musicInfo.split(" - ")[0];
			}
			else
			{
				musicName = musicInfo;
				musicSinger = "unkonw";
			}
		}

		QVariantMap musicMap;

		musicMap["musicName"] = musicName;
		musicMap["musicSinger"] = musicSinger;
		musicMap["musicPath"] = list.filePath();
		musicName = "";
		musicSinger = "";

		int row = musiclist.size();
		musiclist.append(musicMap);

		getMusicinfo_loadmusicList(row, list.filePath());
	}

	endResetModel();
}

void loadlocalMusic::addMusic(const QString& musicPath)
{
	QString srcPath = QUrl(musicPath).toLocalFile();
	QFileInfo file(srcPath);
	QDir().mkpath(QCoreApplication::applicationDirPath() + "/music");

	MusicMetadata meta = MusicMetadataReader::read(srcPath, true);
	QString title = meta.title;
	QString artist = meta.artist;

	if (musicName != "" && musicSinger != "")
	{
		title = musicName;
		artist = musicSinger;
	}
	else if (title.isEmpty() && artist.isEmpty())
	{
		QStringList part = file.completeBaseName().split(" - ");
		if (part.size() == 2)
		{
			title = part[1];
			artist = part[0];
		}
		else
		{
			title = file.completeBaseName();
			artist = "unkonw";
		}
	}

	QString targetPath = QCoreApplication::applicationDirPath() + "/music/" + title + ".mp3";
	if (QFile(targetPath).exists())
		return;

	QVariantMap musicMap;
	musicMap["musicName"] = title;
	musicMap["musicSinger"] = artist;
	musicMap["musicPath"] = targetPath;
	musicMap["musicCover"] = QUrl::fromLocalFile(
		QCoreApplication::applicationDirPath() + "/cover/" + title + ".jpg").toString();

	beginInsertRows(QModelIndex(), musiclist.size(), musiclist.size());
	musiclist.append(musicMap);
	endInsertRows();

	QFile::copy(srcPath, targetPath);
	emit musicAdded(targetPath, title, artist, meta.durationMs / 1000.0);
}

void loadlocalMusic::addMusicLrc(const QString& musicLrcPath,const QString& musicName)
{
	QString srcPath = QUrl(musicLrcPath).toLocalFile();

	QFileInfo fileInfo(musicName);

	QString target = QCoreApplication::applicationDirPath() + "/lrc/" + fileInfo.baseName() + ".lrc";

	if (QFile::exists(target))
	{
		QFile::remove(target);
	}

	QFile::copy(srcPath, target);

	emit musicLrcChanged(musicName);
}

void loadlocalMusic::addMusicCover(const QString& musicLrcPath, const QString& musicName)
{
	QString srcPath = QUrl(musicLrcPath).toLocalFile();
	qDebug() << "loadlocalMusic::addMusicCover:" << musicName;
	QFileInfo fileInfo(musicName);

	QString target = QCoreApplication::applicationDirPath() + "/cover/" + fileInfo.baseName() + ".jpg";

	qDebug() << "loadlocalMusic::addMusicCover target:" << target;

	if (QFile::exists(target))
	{
		QFile::remove(target);
	}

	QFile::copy(srcPath, target);

	emit musicCoverChanged(musicName);
}

int loadlocalMusic::rowCount(const QModelIndex& parent) const
{
	return musiclist.size();
}

QVariant loadlocalMusic::data(const QModelIndex& index, int role) const
{
	if (!index.isValid())
		return {};

	auto& it = musiclist[index.row()];

	switch (role)
	{
		case MusicNameRole:
			return it["musicName"];
			break;
		case MusicPathRole:
			return it["musicPath"];
			break;
		case MusicSingerRole:
			return it["musicSinger"];
			break;
		case MusicCoverRole:
			return it["musicCover"];
			break;
		default:
			break;
	}

	return {};
}

QHash<int, QByteArray> loadlocalMusic::roleNames() const
{
	return 
	{
		{MusicNameRole, "musicName" },
		{ MusicPathRole, "musicPath" },
		{ MusicSingerRole, "musicSinger"},
		{MusicCoverRole, "musicCover" }
	};
}

void loadlocalMusic::removeMusic(int row)
{
	if (row < 0 || row >= musiclist.size())
		return;

	beginRemoveRows(QModelIndex(), row, row);

	QString removePath_music = musiclist.at(row)["musicPath"].toString();
	QFileInfo fileinfo(removePath_music);
	QString removefileName = fileinfo.completeBaseName();

	emit musicAboutToRemove(removefileName);

	QString folder = QCoreApplication::applicationDirPath();
	QString removePath_video = findFile(folder+"/video/", removefileName);
	QString removePath_lrc = findFile(folder + "/lrc/", removefileName);
	QString removePath_pureVoice = findFile(folder + "/pureHumanVoice/", removefileName);
	QString removePath_pureAccompaniment = findFile(folder + "/pureAccompaniment/", removefileName);
	QString removePath_cover = findFile(folder + "/cover/", removefileName);
	QString removePath_surrounding = findFile(folder + "/surrounding/", removefileName);

	QFile::remove(musiclist.at(row)["musicPath"].toString());

	if(!removePath_surrounding.isEmpty())
	{
		QFile::remove(removePath_surrounding);
	}
	if (!removePath_video.isEmpty())
	{
		QFile::remove(removePath_video);
	}
	if (!removePath_lrc.isEmpty())
	{
		QFile::remove(removePath_lrc);
	}
	if (!removePath_pureVoice.isEmpty())
	{
		QFile::remove(removePath_pureVoice);
	}
	if (!removePath_pureAccompaniment.isEmpty())
	{
		QFile::remove(removePath_pureAccompaniment);
	}
	if (!removePath_cover.isEmpty())
	{
		QFile::remove(removePath_cover);
	}

	musiclist.removeAt(row);

	endRemoveRows();
}

void loadlocalMusic::getMusicinfo_loadmusicList(int row, const QString& path)
{
	if (row < 0 || row >= musiclist.size())
		return;

	MusicMetadata meta = MusicMetadataReader::read(path);
	QString title = meta.title;
	QString artist = meta.artist;

	if (title.isEmpty() && artist.isEmpty())
		return;

	QVariantMap& map = musiclist[row];
	if (!title.isEmpty() && map["musicName"].toString() != title)
		map["musicName"] = title;
	if (!artist.isEmpty() && map["musicSinger"].toString() != artist)
		map["musicSinger"] = artist;

	QString targetPath = QCoreApplication::applicationDirPath() + "/music/" + title + ".mp3";
	QString coverPath = QCoreApplication::applicationDirPath() + "/cover/" + title + ".jpg";
	map["musicPath"] = targetPath;
	qDebug() << "coverPath: " << coverPath;
	map["musicCover"] = QUrl::fromLocalFile(coverPath).toString();
}

QString loadlocalMusic::findFile(const QString& folder, const QString& baseName)
{
	QDir dir(folder);

	QStringList files = dir.entryList(
		QStringList(baseName + ".*"),
		QDir::Files);

	if (files.isEmpty())
		return "";

	return dir.absoluteFilePath(files.first());
}

