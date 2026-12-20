#pragma once
#include <QObject>
#include <QString>
#include <QVariant>
#include <QHash>

class QSettings;
class QTimer;

class SettingsStore : public QObject
{
	Q_OBJECT
public:
	explicit SettingsStore(QObject* parent = nullptr);
	~SettingsStore();

	// 禁止拷贝构造与拷贝赋值
	SettingsStore(const SettingsStore&) = delete;
	SettingsStore& operator=(const SettingsStore&) = delete;

	QVariant value(const QString& key, const QVariant& defaultValue = QVariant()) const;
	void setValue(const QString& key, const QVariant& value);
	void setValueDeferred(const QString& key, const QVariant& value);
	void flush();

private:
	QSettings* m_settings = nullptr;
	QTimer* m_saveTimer = nullptr;
	QHash<QString, QVariant> m_pending;
};
