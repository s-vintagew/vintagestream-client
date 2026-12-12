import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'urls.dart';

class VintageStreamApi {
  VintageStreamApi({required String baseUrl, http.Client? client})
    : urls = StreamUrls(baseUrl),
      _client = client ?? http.Client();

  static const _jsonHeaders = {
    'Content-Type': 'application/json',
    'Cache-Control': 'no-store',
  };

  final StreamUrls urls;
  final http.Client _client;

  Future<Library> fetchLibrary() async {
    final res = await _client
        .get(urls.library())
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      throw ApiException('Library failed (${res.statusCode})');
    }
    final body = jsonDecode(res.body);
    if (body is! Map<String, dynamic>) {
      throw ApiException('Library response was not an object');
    }
    return Library.fromJson(body);
  }

  Future<MediaMetadata> fetchMetadata(String id) async {
    final res = await _client
        .get(urls.metadata(id))
        .timeout(const Duration(seconds: 45));
    if (res.statusCode != 200) {
      throw ApiException('Metadata failed (${res.statusCode})');
    }
    final body = jsonDecode(res.body);
    if (body is! Map<String, dynamic>) {
      throw ApiException('Metadata response was not an object');
    }
    return MediaMetadata.fromJson(body);
  }

  Future<WatchRoom> createWatchRoom({
    required String mediaId,
    required String title,
    required String deviceId,
    required String name,
  }) async {
    final body = await _roomJson(
      _client.post(
        urls.createRoom(),
        headers: _jsonHeaders,
        body: jsonEncode({
          'mediaId': mediaId,
          'title': title,
          'deviceId': deviceId,
          'name': name,
        }),
      ),
    );
    return WatchRoom.fromJson(body);
  }

  Future<WatchRoom> joinWatchRoom({
    required String code,
    required String deviceId,
    required String name,
  }) async {
    final roomCode = _normalizeRoomCode(code);
    final body = await _roomJson(
      _client.post(
        urls.roomJoin(roomCode),
        headers: _jsonHeaders,
        body: jsonEncode({'deviceId': deviceId, 'name': name}),
      ),
    );
    return WatchRoom.fromJson(body);
  }

  Future<WatchRoom> postWatchRoomState({
    required String code,
    required String deviceId,
    required bool playing,
    required int positionMs,
  }) async {
    final roomCode = _normalizeRoomCode(code);
    final body = await _roomJson(
      _client.post(
        urls.roomState(roomCode),
        headers: _jsonHeaders,
        body: jsonEncode({
          'deviceId': deviceId,
          'playing': playing,
          'positionMs': positionMs,
        }),
      ),
    );
    return WatchRoom.fromJson(body);
  }

  Future<WatchRoom> heartbeatWatchRoom({
    required String code,
    required String deviceId,
    int? positionMs,
  }) async {
    final roomCode = _normalizeRoomCode(code);
    final payload = <String, dynamic>{'deviceId': deviceId};
    if (positionMs != null) payload['positionMs'] = positionMs;
    final body = await _roomJson(
      _client.post(
        urls.roomHeartbeat(roomCode),
        headers: _jsonHeaders,
        body: jsonEncode(payload),
      ),
    );
    return WatchRoom.fromJson(body);
  }

  Future<WatchRoom> syncWatchRoom({
    required String code,
    required String deviceId,
  }) async {
    final roomCode = _normalizeRoomCode(code);
    final body = await _roomJson(
      _client.post(
        urls.roomSync(roomCode),
        headers: _jsonHeaders,
        body: jsonEncode({'deviceId': deviceId}),
      ),
    );
    return WatchRoom.fromJson(body);
  }

  Future<void> leaveWatchRoom({
    required String code,
    required String deviceId,
  }) async {
    final roomCode = _normalizeRoomCode(code);
    if (roomCode.isEmpty) return;
    try {
      await _roomJson(
        _client.post(
          urls.roomLeave(roomCode),
          headers: _jsonHeaders,
          body: jsonEncode({'deviceId': deviceId}),
        ),
      );
    } catch (_) {
      // Leaving is best-effort. A closed room should not block exiting the player.
    }
  }

  Future<Map<String, dynamic>> _roomJson(Future<http.Response> request) async {
    final res = await request.timeout(const Duration(seconds: 20));
    Object? decoded;
    try {
      if (res.body.isNotEmpty) decoded = jsonDecode(res.body);
    } catch (_) {}
    final map = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{};
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final err = map['error'];
      throw ApiException(
        err is String && err.isNotEmpty
            ? err
            : 'Room request failed (${res.statusCode})',
        status: res.statusCode,
      );
    }
    return map;
  }

  void close() => _client.close();
}

String _normalizeRoomCode(String code) =>
    code.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

class ApiException implements Exception {
  ApiException(this.message, {this.status});
  final String message;
  final int? status;

  @override
  String toString() => message;
}
