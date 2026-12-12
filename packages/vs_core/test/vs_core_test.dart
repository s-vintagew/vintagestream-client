import 'package:flutter_test/flutter_test.dart';
import 'package:vs_core/vs_core.dart';

void main() {
  test('library parse ignores server path', () {
    final library = Library.fromJson({
      'movies': [
        {
          'id': 'abc',
          'title': 'Test',
          'type': 'movie',
          'path': '/secret/disk/path.mkv',
          'posterPath': 'https://example.com/p.jpg',
        },
      ],
      'shows': [],
      'marvel': [],
    });
    expect(library.movies.single.id, 'abc');
    expect(library.movies.single.title, 'Test');
  });

  test('watch room snapshot parse', () {
    final room = WatchRoom.fromJson({
      'code': 'K7MQ',
      'mediaId': 'abc',
      'title': 'Test',
      'hostDeviceId': 'host-1',
      'playing': true,
      'positionMs': 15000,
      'updatedAt': 1000,
      'syncAt': 2000,
      'syncedDeviceId': 'guest-1',
      'createdAt': 500,
      'serverNow': 2500,
      'memberCount': 2,
      'members': [
        {
          'deviceId': 'host-1',
          'name': 'Ada',
          'isHost': true,
          'positionMs': 18000,
        },
        {
          'deviceId': 'guest-1',
          'name': 'Bea',
          'isHost': false,
          'positionMs': 15000,
        },
      ],
    });
    expect(room.code, 'K7MQ');
    expect(room.playing, isTrue);
    expect(room.syncAt, 2000);
    expect(room.members.first.isHost, isTrue);
    expect(room.members.last.positionMs, 15000);
  });

  test('display name cleaning', () {
    expect(cleanDisplayName('  Ada  ', fallback: 'Guest'), 'Ada');
    expect(cleanDisplayName('', fallback: 'Guest'), 'Guest');
    expect(cleanDisplayName('x' * 40, fallback: 'Guest').length, 32);
    expect(generatedDisplayName('ab12-cdef'), 'Viewer AB12');
  });

  test('device id is a uuid', () {
    final id = generateDeviceId();
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
    );
  });

  test('room urls', () {
    final urls = StreamUrls('https://stream.example.org/');
    expect(
      urls.createRoom().toString(),
      'https://stream.example.org/api/rooms',
    );
    expect(
      urls.roomSync('K7MQ').toString(),
      'https://stream.example.org/api/rooms/K7MQ/sync',
    );
  });

  test('original stream url', () {
    final urls = StreamUrls('https://stream.example.org/');
    expect(
      urls.originalStream('id1').toString(),
      'https://stream.example.org/stream?id=id1&resolution=original',
    );
  });

  test('original download url', () {
    final urls = StreamUrls('https://stream.example.org/');
    expect(
      urls.originalDownload('id1').toString(),
      'https://stream.example.org/stream?id=id1&resolution=original&download=true',
    );
  });

  test('mobile update parse', () {
    final info = MobileUpdateInfo.fromJson(
      {
        'versionName': '0.2.0',
        'versionCode': 2,
        'sha256': 'abc',
        'notes': 'ota',
        'mandatory': false,
      },
      apkUrl: Uri.parse(
        'https://github.com/example/repo/releases/download/0.2.0%2B2/app.apk',
      ),
    );
    expect(info.versionCode, 2);
    expect(info.apkUrl.host, 'github.com');
  });
}
