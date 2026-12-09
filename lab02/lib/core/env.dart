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

  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'restcountries.com',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
