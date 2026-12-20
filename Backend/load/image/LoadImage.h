#pragma once
#include <QAbstractListModel>
#include <QVariantMap>
#include <QList>
#include <QUrl>

class SettingsStore;

class LoadbgImage : public QAbstractListModel
{
	Q_OBJECT

	Q_PROPERTY(QUrl bgPath
		READ changedBg
		NOTIFY bgchanged)

public:
	explicit LoadbgImage(QObject* parent = nullptr, QString _path = " ", SettingsStore* _settings = nullptr);
	~LoadbgImage();

public:
	enum ImageRoles
	{
		ImageNameRole = Qt::UserRole + 1,
		ImagePathRole,
	};

	Q_INVOKABLE void loadImagelist();
	Q_INVOKABLE void removeImage(int row);
	Q_INVOKABLE void setbgImage(const QUrl& bgPath);
	Q_INVOKABLE void addbgImage(const QUrl& bgPath);
	Q_INVOKABLE void setbgImage();

public:
	int rowCount(const QModelIndex& parent = QModelIndex()) const override;
	QVariant data(const QModelIndex& index, int role) const override;
	QHash<int, QByteArray> roleNames() const override;
	QUrl changedBg() const { return _bgPath; }

signals:
	void imagelistChanged();
	void bgchanged();

private:
	QList<QVariantMap> imagelist;

	QString path = "";
	QString imageName = "";
	QUrl _bgPath;
	SettingsStore* settings = nullptr;
};
