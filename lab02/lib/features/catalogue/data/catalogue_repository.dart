import 'catalogue_result.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> load({String query = '', required String region});
}
