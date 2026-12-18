import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/pantry_item.dart';

class ItemLocalDataSource {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.itemsBox);
    await Hive.openBox(AppConstants.metaBox);
  }

  Box get _items => Hive.box(AppConstants.itemsBox);
  Box get _meta => Hive.box(AppConstants.metaBox);

  List<PantryItem> getAll() => _items.values
      .map((v) => PantryItem.fromMap(Map<String, dynamic>.from(v as Map)))
      .toList();

  List<PantryItem> getVisible() {
    final items = getAll()
        .where((i) => i.syncStatus != SyncStatus.pendingDelete)
        .toList();
    items.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return items;
  }

  List<PantryItem> getPending() =>
      getAll().where((i) => i.isPendingSync).toList();

  PantryItem? getById(String id) {
    final raw = _items.get(id);
    return raw == null
        ? null
        : PantryItem.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> save(PantryItem item) => _items.put(item.id, item.toMap());

  Future<void> saveAll(List<PantryItem> items) =>
      _items.putAll({for (final i in items) i.id: i.toMap()});

  Future<void> remove(String id) => _items.delete(id);

  Future<void> clear() async {
    await _items.clear();
    await _meta.delete('lastSyncTime');
  }

  String? get ownerId => _meta.get('ownerId') as String?;

  Future<void> setOwnerId(String? id) =>
      id == null ? _meta.delete('ownerId') : _meta.put('ownerId', id);


  DateTime? get lastSyncTime {
    final raw = _meta.get('lastSyncTime') as String?;
    return raw == null ? null : DateTime.parse(raw);
  }

  Future<void> setLastSyncTime(DateTime time) =>
      _meta.put('lastSyncTime', time.toIso8601String());
}
