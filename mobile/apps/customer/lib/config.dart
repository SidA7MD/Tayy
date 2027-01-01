/// Set at build time: flutter run --dart-define-from-file=env/dev.json (mobile/CLAUDE.md).
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5080/v1',
);

/// Compared with the server's `minVersion` at every start. Keep it equal to `version` in pubspec.yaml.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');

const storeUrl =
    'https://play.google.com/store/apps/details?id=mr.thiyabi.customer';
