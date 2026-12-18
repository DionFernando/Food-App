import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../models/pantry_item.dart';

class ItemRemoteDataSource {
  ItemRemoteDataSource(this._api);
  final ApiClient _api;

  Future<List<PantryItem>> getAll() async {
    final res = await _api.get('/items');
    final list = res['items'];
    if (list is! List) throw _invalid();
    try {
      return list
          .map((e) => PantryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      throw _invalid();
    }
  }

  Future<PantryItem> create(PantryItem item) async =>
      _parseItem(await _api.post('/items', body: item.toJson()));

  Future<PantryItem> update(PantryItem item) async =>
      _parseItem(await _api.put('/items/${item.id}', body: item.toJson()));

  Future<void> delete(String id) async {
    await _api.delete('/items/$id');
  }

  static PantryItem? serverItemFromConflict(ApiException e) {
    final raw = e.data?['serverItem'];
    if (raw is! Map) return null;
    try {
      return PantryItem.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  PantryItem _parseItem(Map<String, dynamic> res) {
    final raw = res['item'];
    if (raw is! Map) throw _invalid();
    try {
      return PantryItem.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      throw _invalid();
    }
  }

  ApiException _invalid() => const ApiException(
        'Invalid item data from the server',
        type: ApiErrorType.invalidResponse,
      );
}
