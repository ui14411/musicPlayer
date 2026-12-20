#pragma once
#include <QObject>
#include <QString>

class SettingsStore;

class UiState : public QObject
{
	Q_OBJECT

	Q_PROPERTY(float transprant
		READ getTransprant WRITE setTransprant
		NOTIFY transprantChanged)

	Q_PROPERTY(QString lrcColor
		READ getLrcColor WRITE setLrcColor
		NOTIFY lrcColorChanged)

	Q_PROPERTY(QString spectrumColor
		READ getSpectrumColor WRITE setSpectrumColor
		NOTIFY spectrumColorChanged)

	Q_PROPERTY(int panelModel
		READ getPanelmodel WRITE setPanelmodel
		NOTIFY panelModelChanged)

	Q_PROPERTY(qint64 lyricOffset
		READ getlyricOffset WRITE setlyricOffset
		NOTIFY lyricOffsetChanged)

public:
	explicit UiState(SettingsStore* _settings = nullptr, QObject* parent = nullptr);
	UiState(const UiState&) = delete;
	UiState& operator=(const UiState&) = delete;

public:
	float getTransprant() const { return m_transprant; }
	void setTransprant(float transparent);

	QString getLrcColor() const { return m_lrcColor; }
	void setLrcColor(const QString& color);

	QString getSpectrumColor() const { return m_spectrumColor; }
	void setSpectrumColor(const QString& color);

	int getPanelmodel() const { return m_panelModel; }
	void setPanelmodel(int model);

	qint64 getlyricOffset() const { return m_lyricOffset; }
	void setlyricOffset(qint64 offset);

signals:
	void transprantChanged();
	void lrcColorChanged();
	void spectrumColorChanged();
	void panelModelChanged();
	void lyricOffsetChanged();

private:
	SettingsStore* settings = nullptr;

	float m_transprant = 0.3f;
	QString m_lrcColor = "";
	QString m_spectrumColor = "";
	int m_panelModel = 0;
	qint64 m_lyricOffset = 0;
};
