#include "Backend/core/metadata/MusicMetadataReader.h"

#include <QUrl>

extern "C"
{
#include <libavformat/avformat.h>
#include <libavutil/dict.h>
}

namespace
{
	QString dictValue(AVDictionary* dict, const char* key)
	{
		const AVDictionaryEntry* entry = av_dict_get(dict, key, nullptr, 0);
		if (!entry || !entry->value)
			return QString();
		return QString::fromUtf8(entry->value).trimmed();
	}
}

MusicMetadata MusicMetadataReader::read(const QString& filePath, bool withDuration)
{
	MusicMetadata meta;

	QString localPath = filePath;
	QUrl url(filePath);
	if (url.isLocalFile())
		localPath = url.toLocalFile();
	if (localPath.isEmpty())
		return meta;

	AVFormatContext* fmtCtx = nullptr;
	const QByteArray encodedPath = localPath.toUtf8();
	if (avformat_open_input(&fmtCtx, encodedPath.constData(), nullptr, nullptr) < 0)
		return meta;

	if (withDuration)
		avformat_find_stream_info(fmtCtx, nullptr);

	meta.title = dictValue(fmtCtx->metadata, "title");
	meta.artist = dictValue(fmtCtx->metadata, "artist");
	if (meta.artist.isEmpty())
		meta.artist = dictValue(fmtCtx->metadata, "album_artist");
	if (meta.artist.isEmpty())
		meta.artist = dictValue(fmtCtx->metadata, "author");

	if (withDuration)
	{
		if (fmtCtx->duration != AV_NOPTS_VALUE && fmtCtx->duration > 0)
		{
			meta.durationMs = fmtCtx->duration / 1000;
		}
		else
		{
			for (unsigned i = 0; i < fmtCtx->nb_streams; ++i)
			{
				AVStream* st = fmtCtx->streams[i];
				if (st->codecpar->codec_type == AVMEDIA_TYPE_AUDIO && st->duration != AV_NOPTS_VALUE)
				{
					meta.durationMs = static_cast<qint64>(st->duration * av_q2d(st->time_base) * 1000.0);
					break;
				}
			}
		}
	}

	avformat_close_input(&fmtCtx);
	return meta;
}
