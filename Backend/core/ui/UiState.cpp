#include "Backend/core/ui/UiState.h"
#include "Backend/core/settings/SettingsStore.h"

UiState::UiState(SettingsStore* _settings, QObject* parent)
	: QObject(parent)
	, settings(_settings ? _settings : new SettingsStore(this))
{
	m_transprant = settings->value("transprant", 0.3).toFloat();
	m_lrcColor = settings->value("lrcColor", "purple").toString();
	m_spectrumColor = settings->value("sepctrumColor", "purple").toString();
}

void UiState::setTransprant(float transparent)
{
	m_transprant = transparent;
	settings->setValueDeferred("transprant", m_transprant);
	emit transprantChanged();
}

void UiState::setLrcColor(const QString& color)
{
	m_lrcColor = color;
	settings->setValue("lrcColor", m_lrcColor);
	emit lrcColorChanged();
}

void UiState::setSpectrumColor(const QString& color)
{
	m_spectrumColor = color;
	settings->setValue("sepctrumColor", m_spectrumColor);
	emit spectrumColorChanged();
}

void UiState::setPanelmodel(int model)
{
	m_panelModel = model;
	emit panelModelChanged();
}

void UiState::setlyricOffset(qint64 offset)
{
	if (m_lyricOffset == offset)
		return;

	m_lyricOffset = offset;
	emit lyricOffsetChanged();
}
