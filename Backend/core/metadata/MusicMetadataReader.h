#pragma once
#include <QString>

struct MusicMetadata
{
	QString title;
	QString artist;
	qint64 durationMs = 0;
};

namespace MusicMetadataReader
{
	// Reads title/artist (and optionally duration) from an audio file via FFmpeg.
	MusicMetadata read(const QString& filePath, bool withDuration = false);
}
