#include "Backend/load/image/LoadImage.h"

#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QCoreApplication>
#include <QFileSystemWatcher>
#include <algorithm>
#include <iostream>

#include "Backend/core/settings/SettingsStore.h"

LoadbgImage::LoadbgImage(QObject* parent, QString _path, SettingsStore* _settings)
	:QAbstractListModel(parent),path(_path),settings(_settings ? _settings : new SettingsStore(this))
{
    QFileSystemWatcher* watcher = new QFileSystemWatcher(this);

    watcher->addPath(path);

    connect(watcher, &QFileSystemWatcher::directoryChanged, this, &LoadbgImage::loadImagelist);

    _bgPath = QUrl::fromLocalFile(settings->value("background", "").toString());
}

LoadbgImage::~LoadbgImage()
{
}

void LoadbgImage::loadImagelist()
{
    imagelist.clear();

    beginResetModel();

    QDir dir(path);

    QStringList filters;
    filters << "*.jpg" << "*.jpeg" << "*.png" << "*.bmp" << "*.webp";

    QFileInfoList filelist = dir.entryInfoList(filters, QDir::Files);

    for (const QFileInfo& file : filelist)
    {
        QVariantMap imageMap;

        imageMap["imageName"] = file.completeBaseName();
        imageMap["imagePath"] = file.filePath();

        imagelist.append(imageMap);
    }

    endResetModel();
}

void LoadbgImage::removeImage(int row)
{
    if (row < 0 || row >= imagelist.size())
        return;

    beginRemoveRows(QModelIndex(), row, row);

    QFile::remove(
        imagelist[row]["imagePath"].toString());

    imagelist.removeAt(row);

    endRemoveRows();
}

int LoadbgImage::rowCount(const QModelIndex&) const
{
    return imagelist.size();
}

QVariant LoadbgImage::data(const QModelIndex& index,
    int role) const
{
    if (!index.isValid())
        return {};

    const auto& it = imagelist[index.row()];

    switch (role)
    {
    case ImageNameRole:
        return it["imageName"];

    case ImagePathRole:
        return it["imagePath"];

    default:
        return {};
    }
}

QHash<int, QByteArray> LoadbgImage::roleNames() const
{
    return
    {
        {ImageNameRole,"imageName"},
        {ImagePathRole,"imagePath"}
    };
}

void LoadbgImage::setbgImage(const QUrl& bgPath)
{
    QString p = bgPath.isLocalFile() ? bgPath.toLocalFile()
        : QUrl::fromPercentEncoding(bgPath.toString().toUtf8());

    this->_bgPath = QUrl::fromLocalFile(p);

    settings->setValue("background", p);

    emit bgchanged();
}

void LoadbgImage::addbgImage(const QUrl& bgPath)
{
    QString filePath = QCoreApplication::applicationDirPath() + "/Image/";

    QString _bgPath = QUrl(bgPath).toLocalFile();

    QDir().mkpath(filePath);

    QString targetPath = filePath + QFileInfo(_bgPath).fileName();

    bool ok = QFile::copy(_bgPath, targetPath);

    if (ok) {
        this->_bgPath = QUrl::fromLocalFile(targetPath);
        settings->setValue("background", targetPath);
        emit bgchanged();
    }
}

void LoadbgImage::setbgImage()
{
    if (!this->_bgPath.isEmpty() && QFile(this->_bgPath.toLocalFile()).exists())
    {
        return;
    }
    QString filePath = QCoreApplication::applicationDirPath() + "/Image/";

    QDir().mkpath(filePath);

    QDir dir(filePath);

    QFileInfoList filelist = dir.entryInfoList(QDir::Files);

    if (filelist.isEmpty())
    {
        this->_bgPath = "";
        emit bgchanged();
        return;
    }

    std::sort(filelist.begin(), filelist.end(),
        [](const QFileInfo& a, const QFileInfo& b)
        {
            return a.birthTime() > b.birthTime();
        });

    this->_bgPath = QUrl::fromLocalFile(filelist[0].absoluteFilePath());
    settings->setValue("background", filelist[0].absoluteFilePath());
    emit bgchanged();
}