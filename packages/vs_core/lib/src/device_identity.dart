import 'dart:math';

/// Anonymous install id. Persisted by [AppSettings]; never derived from hardware.
String generateDeviceId() {
  final rand = Random.secure();
  final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Stable label when the person has not chosen a name yet.
String generatedDisplayName(String deviceId) {
  final compact = deviceId.replaceAll('-', '');
  final tag = (compact.length >= 4 ? compact.substring(0, 4) : compact)
      .toUpperCase();
  if (tag.isEmpty) return 'Guest';
  return 'Viewer $tag';
}

/// Trimmed room name, at most 32 characters. Empty input becomes [fallback].
String cleanDisplayName(String? name, {required String fallback}) {
  final trimmed = (name ?? '').trim();
  if (trimmed.isEmpty) return fallback;
  if (trimmed.length <= 32) return trimmed;
  return trimmed.substring(0, 32);
}
