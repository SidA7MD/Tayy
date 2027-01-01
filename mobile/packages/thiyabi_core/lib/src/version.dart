/// True when [version] is older than [minimum], comparing numbers part by part: 1.10.0 is newer than 1.9.3.
/// A missing or unreadable minimum never blocks anyone.
bool isOlderThan(String version, String? minimum) {
  if (minimum == null || minimum.isEmpty) return false;
  List<int> parts(String v) => [
    for (final p in v.split('+').first.split('.')) int.tryParse(p) ?? 0,
  ];
  final have = parts(version);
  final need = parts(minimum);
  for (var i = 0; i < 3; i++) {
    final a = i < have.length ? have[i] : 0;
    final b = i < need.length ? need[i] : 0;
    if (a != b) return a < b;
  }
  return false;
}

/// The oldest version allowed for this app on this platform, from the public config's `minVersion`.
String? minimumFor(
  Map<String, Object?> minVersion, {
  required String app,
  required String platform,
}) {
  final byPlatform = minVersion[app];
  return byPlatform is Map ? byPlatform[platform]?.toString() : null;
}
