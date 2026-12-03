// The only file that knows the variable names
abstract final class Env {
  static const artHost = String.fromEnvironment(
    'ART_HOST',
    defaultValue: 'openaccess-api.clevelandart.org',
  );
  static const exhibitHost = String.fromEnvironment(
    'EXHIBIT_HOST',
    defaultValue: 'exhibit.invalid',
  );
  static const exhibitPath = String.fromEnvironment(
    'EXHIBIT_PATH',
    defaultValue: '/api/v1/placements',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
