class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.type,
    this.tmdbId,
    this.originalTitle,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.voteAverage,
    this.marvel = false,
    this.marvelOrder,
    this.marvelPhase,
    this.episodes = const [],
  });

  final String id;
  final String title;
  final String type; // movie | tv
  final int? tmdbId;
  final String? originalTitle;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final double? voteAverage;
  final bool marvel;
  final int? marvelOrder;
  final String? marvelPhase;
  final List<Episode> episodes;

  bool get isShow => type == 'tv' || episodes.isNotEmpty;

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final episodesRaw = json['episodes'];
    return MediaItem(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? 'Untitled',
      type: (json['type'] as String?) ?? 'movie',
      tmdbId: _asInt(json['tmdbId']),
      originalTitle: json['originalTitle'] as String?,
      posterPath: json['posterPath'] as String?,
      backdropPath: json['backdropPath'] as String?,
      overview: json['overview'] as String?,
      voteAverage: _asDouble(json['voteAverage']),
      marvel: json['marvel'] == true,
      marvelOrder: _asInt(json['marvelOrder']),
      marvelPhase: json['marvelPhase'] as String?,
      episodes: episodesRaw is List
          ? episodesRaw
                .whereType<Map>()
                .map((e) => Episode.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }
}

class Episode {
  const Episode({
    required this.id,
    required this.title,
    this.season,
    this.episode,
    this.originalTitle,
  });

  final String id;
  final String title;
  final int? season;
  final int? episode;
  final String? originalTitle;

  String get label {
    if (season != null && episode != null) {
      final s = season!.toString().padLeft(2, '0');
      final e = episode!.toString().padLeft(2, '0');
      return 'S${s}E$e · $title';
    }
    return title;
  }

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? 'Episode',
      season: _asInt(json['season']),
      episode: _asInt(json['episode']),
      originalTitle: json['originalTitle'] as String?,
    );
  }
}

class Library {
  const Library({
    this.movies = const [],
    this.shows = const [],
    this.marvel = const [],
  });

  final List<MediaItem> movies;
  final List<MediaItem> shows;
  final List<MediaItem> marvel;

  factory Library.fromJson(Map<String, dynamic> json) {
    List<MediaItem> parse(String key) {
      final raw = json[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => MediaItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return Library(
      movies: parse('movies'),
      shows: parse('shows'),
      marvel: parse('marvel'),
    );
  }

  List<MediaItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    bool match(MediaItem m) =>
        m.title.toLowerCase().contains(q) ||
        (m.overview?.toLowerCase().contains(q) ?? false);
    return [
      ...movies.where(match),
      ...shows.where(match),
      ...marvel.where(match),
    ];
  }
}

class WatchRoomMember {
  const WatchRoomMember({
    required this.deviceId,
    required this.name,
    required this.isHost,
    this.lastSeen,
    this.positionMs,
  });

  final String deviceId;
  final String name;
  final bool isHost;
  final int? lastSeen;
  final int? positionMs;

  factory WatchRoomMember.fromJson(Map<String, dynamic> json) {
    return WatchRoomMember(
      deviceId: (json['deviceId'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Guest',
      isHost: json['isHost'] == true,
      lastSeen: _asInt(json['lastSeen']),
      positionMs: _asInt(json['positionMs']),
    );
  }
}

class WatchRoom {
  const WatchRoom({
    required this.code,
    required this.mediaId,
    required this.title,
    required this.hostDeviceId,
    required this.playing,
    required this.positionMs,
    required this.updatedAt,
    required this.syncAt,
    required this.createdAt,
    required this.members,
    required this.memberCount,
    required this.serverNow,
    this.syncedDeviceId,
  });

  final String code;
  final String mediaId;
  final String title;
  final String hostDeviceId;
  final bool playing;
  final int positionMs;
  final int updatedAt;
  final int syncAt;
  final String? syncedDeviceId;
  final int createdAt;
  final List<WatchRoomMember> members;
  final int memberCount;
  final int serverNow;

  factory WatchRoom.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    final members = rawMembers is List
        ? rawMembers
              .whereType<Map>()
              .map(
                (entry) =>
                    WatchRoomMember.fromJson(Map<String, dynamic>.from(entry)),
              )
              .toList()
        : const <WatchRoomMember>[];
    return WatchRoom(
      code: (json['code'] as String?) ?? '',
      mediaId: (json['mediaId'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      hostDeviceId: (json['hostDeviceId'] as String?) ?? '',
      playing: json['playing'] == true,
      positionMs: _asInt(json['positionMs']) ?? 0,
      updatedAt: _asInt(json['updatedAt']) ?? 0,
      syncAt: _asInt(json['syncAt']) ?? 0,
      syncedDeviceId: json['syncedDeviceId'] as String?,
      createdAt: _asInt(json['createdAt']) ?? 0,
      members: members,
      memberCount: _asInt(json['memberCount']) ?? members.length,
      serverNow: _asInt(json['serverNow']) ?? 0,
    );
  }
}

class MobileUpdateInfo {
  const MobileUpdateInfo({
    required this.versionName,
    required this.versionCode,
    required this.apkUrl,
    this.sha256,
    this.notes = '',
    this.mandatory = false,
    this.publishedAt,
  });

  final String versionName;
  final int versionCode;
  final Uri apkUrl;
  final String? sha256;
  final String notes;
  final bool mandatory;
  final String? publishedAt;

  factory MobileUpdateInfo.fromJson(
    Map<String, dynamic> json, {
    required Uri apkUrl,
  }) {
    final remote = json['apkUrl'] as String?;
    return MobileUpdateInfo(
      versionName: (json['versionName'] as String?) ?? '',
      versionCode: _asInt(json['versionCode']) ?? 0,
      apkUrl: (remote != null && remote.startsWith('http'))
          ? Uri.parse(remote)
          : apkUrl,
      sha256: json['sha256'] as String?,
      notes: (json['notes'] as String?) ?? '',
      mandatory: json['mandatory'] == true,
      publishedAt: json['publishedAt'] as String?,
    );
  }
}

class SubtitleTrackInfo {
  const SubtitleTrackInfo({
    required this.index,
    required this.source,
    required this.kind,
    required this.supported,
    this.language,
    this.title,
    this.codec,
  });

  final dynamic index;
  final String source; // embedded | file
  final String kind; // text | image | unknown
  final bool supported;
  final String? language;
  final String? title;
  final String? codec;

  bool get isExternal => source == 'file' || index.toString().startsWith('f');

  String get label {
    final lang = (language == null || language == 'und') ? null : language;
    final base = title?.trim().isNotEmpty == true
        ? (lang != null ? '$lang · $title' : title!)
        : (lang ?? 'Track $index');
    if (!supported && kind == 'image') return '$base (image)';
    return base;
  }

  factory SubtitleTrackInfo.fromJson(Map<String, dynamic> json) {
    return SubtitleTrackInfo(
      index: json['index'],
      source: (json['source'] as String?) ?? 'embedded',
      kind: (json['kind'] as String?) ?? 'text',
      supported: json['supported'] != false,
      language: json['language'] as String?,
      title: json['title'] as String?,
      codec: json['codec'] as String?,
    );
  }
}

class MediaMetadata {
  const MediaMetadata({
    this.duration,
    this.videoCodec,
    this.audioCodec,
    this.width,
    this.height,
    this.playMode,
    this.subtitles = const [],
  });

  final double? duration;
  final String? videoCodec;
  final String? audioCodec;
  final int? width;
  final int? height;
  final String? playMode;
  final List<SubtitleTrackInfo> subtitles;

  factory MediaMetadata.fromJson(Map<String, dynamic> json) {
    final subs = json['subtitles'];
    return MediaMetadata(
      duration: _asDouble(json['duration']),
      videoCodec: json['videoCodec'] as String?,
      audioCodec: json['audioCodec'] as String?,
      width: _asInt(json['width']),
      height: _asInt(json['height']),
      playMode: json['playMode'] as String?,
      subtitles: subs is List
          ? subs
                .whereType<Map>()
                .map(
                  (e) =>
                      SubtitleTrackInfo.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
