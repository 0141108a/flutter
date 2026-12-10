abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: 'example.mockapi.io',
  );

  static const collectionBasePath = String.fromEnvironment(
    'COLLECTION_BASE_PATH',
    defaultValue: '/api/v1',
  );

  // https for any hosted backend; http only for a local mock in debug.
  static const collectionScheme = String.fromEnvironment(
    'COLLECTION_SCHEME',
    defaultValue: 'https',
  );

  // 0 = scheme default port (443/80); set e.g. 3000 for a local mock.
  static const collectionPort = int.fromEnvironment(
    'COLLECTION_PORT',
    defaultValue: 0,
  );

  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'countries.dev',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
