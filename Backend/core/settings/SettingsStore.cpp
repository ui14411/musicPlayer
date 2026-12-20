#include "Backend/core/settings/SettingsStore.h"

#include <QCoreApplication>
#include <QDir>
#include <QSettings>
#include <QTimer>

SettingsStore::SettingsStore(QObject* parent)
	: QObject(parent)
{
	QString configDir = QCoreApplication::applicationDirPath() + "/config";
	QDir().mkpath(configDir);
	m_settings = new QSettings(configDir + "/setting.ini", QSettings::IniFormat, this);

	m_saveTimer = new QTimer(this);
	m_saveTimer->setSingleShot(true);
	connect(m_saveTimer, &QTimer::timeout, this, &SettingsStore::flush);
}

SettingsStore::~SettingsStore()
{
	flush();
}

QVariant SettingsStore::value(const QString& key, const QVariant& defaultValue) const
{
	if (m_pending.contains(key))
		return m_pending.value(key);
	return m_settings->value(key, defaultValue);
}

void SettingsStore::setValue(const QString& key, const QVariant& value)
{
	m_pending.remove(key);
	m_settings->setValue(key, value);
}

void SettingsStore::setValueDeferred(const QString& key, const QVariant& value)
{
	m_pending.insert(key, value);
	m_saveTimer->start(1000);
}

void SettingsStore::flush()
{
	if (m_pending.isEmpty())
		return;
	for (auto it = m_pending.constBegin(); it != m_pending.constEnd(); ++it)
		m_settings->setValue(it.key(), it.value());
	m_pending.clear();
	m_settings->sync();
}
