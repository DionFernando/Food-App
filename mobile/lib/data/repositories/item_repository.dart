import '../../core/network/api_exception.dart';
import '../datasources/local/item_local_datasource.dart';
import '../datasources/remote/item_remote_datasource.dart';
import '../models/pantry_item.dart';

class SyncResult {
  const SyncResult({this.pushed = 0, this.conflicts = 0, this.failed = 0});

  final int pushed;    
  final int conflicts; 
  final int failed;    

  bool get hasChanges => pushed > 0 || conflicts > 0 || failed > 0;

  String get message {
    if (!hasChanges) return 'Everything is up to date';
    final parts = <String>[];
    if (pushed > 0) parts.add('$pushed change${pushed == 1 ? '' : 's'} synced');
    if (conflicts > 0) {
      parts.add('$conflicts item${conflicts == 1 ? '' : 's'} updated from another device');
    }
    if (failed > 0) parts.add('$failed could not be synced');
    return parts.join(' • ');
  }
}

class ItemRepository {
  ItemRepository(this._remote, this._local);

  final ItemRemoteDataSource _remote;
  final ItemLocalDataSource _local;
  bool _isSyncing = false;

  List<PantryItem> getLocalItems() => _local.getVisible();
  int get pendingCount => _local.getPending().length;
  DateTime? get lastSyncTime => _local.lastSyncTime;
  String? get ownerId => _local.ownerId;

  Future<void> setOwner(String? userId) => _local.setOwnerId(userId);
  Future<void> clearLocal() => _local.clear();

  Future<PantryItem> create(PantryItem item, {required bool online}) async {
    final pending = item.copyWith(syncStatus: SyncStatus.pendingCreate);
    await _local.save(pending);
    if (!online) return pending;

    try {
      final saved = await _remote.create(pending);
      await _local.save(saved);
      return saved;
    } on ApiException catch (e) {
      if (_keepForLater(e)) return pending;
      await _local.remove(item.id); 
      rethrow;
    }
  }

  Future<PantryItem> update(PantryItem item, {required bool online}) async {
    final previous = _local.getById(item.id);
    final status = previous?.syncStatus == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;
    final pending = item.copyWith(syncStatus: status);
    await _local.save(pending);
    if (!online) return pending;

    try {
      final saved = status == SyncStatus.pendingCreate
          ? await _remote.create(pending)
          : await _remote.update(pending);
      await _local.save(saved);
      return saved;
    } on ApiException catch (e) {
      if (_keepForLater(e)) return pending;
      if (e.type == ApiErrorType.conflict) {
        final serverItem = ItemRemoteDataSource.serverItemFromConflict(e);
        if (serverItem != null) await _local.save(serverItem);
        rethrow;
      }
      if (e.type == ApiErrorType.notFound) {
        await _local.remove(item.id); 
        rethrow;
      }
      if (previous != null) await _local.save(previous); 
      rethrow;
    }
  }

  Future<bool> delete(String id, {required bool online}) async {
    final item = _local.getById(id);
    if (item == null) return true;

    if (item.syncStatus == SyncStatus.pendingCreate) {
      await _local.remove(id);
      return true;
    }

    await _local.save(item.copyWith(syncStatus: SyncStatus.pendingDelete));
    if (!online) return false;

    try {
      await _remote.delete(id);
      await _local.remove(id);
      return true;
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.notFound) {
        await _local.remove(id); 
        return true;
      }
      if (_keepForLater(e)) return false;
      await _local.save(item); 
      rethrow;
    }
  }

  Future<SyncResult> sync() async {
    if (_isSyncing) return const SyncResult();
    _isSyncing = true;

    var pushed = 0;
    var conflicts = 0;
    var failed = 0;

    try {
      for (final item in _local.getPending()) {
        try {
          if (item.syncStatus == SyncStatus.pendingCreate) {
            await _local.save(await _remote.create(item));
          } else if (item.syncStatus == SyncStatus.pendingUpdate) {
            await _local.save(await _remote.update(item));
          } else if (item.syncStatus == SyncStatus.pendingDelete) {
            await _remote.delete(item.id);
            await _local.remove(item.id);
          }
          pushed++;
        } on ApiException catch (e) {
          if (_keepForLater(e)) rethrow;

          if (e.type == ApiErrorType.conflict) {
            final serverItem = ItemRemoteDataSource.serverItemFromConflict(e);
            if (serverItem != null) await _local.save(serverItem);
            conflicts++;
          } else if (e.type == ApiErrorType.notFound) {
            await _local.remove(item.id); 
            pushed++;
          } else {
            failed++;
          }
        }
      }

      final serverItems = await _remote.getAll();
      await _merge(serverItems);
      await _local.setLastSyncTime(DateTime.now());

      return SyncResult(pushed: pushed, conflicts: conflicts, failed: failed);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _merge(List<PantryItem> serverItems) async {
    final local = {for (final i in _local.getAll()) i.id: i};
    final serverIds = serverItems.map((i) => i.id).toSet();

    final toSave = serverItems.where((s) {
      final l = local[s.id];
      return l == null || !l.isPendingSync;
    }).toList();
    await _local.saveAll(toSave);
    for (final l in local.values) {
      if (!l.isPendingSync && !serverIds.contains(l.id)) {
        await _local.remove(l.id);
      }
    }
  }

  bool _keepForLater(ApiException e) =>
      e.isConnectionProblem || e.type == ApiErrorType.unauthorized;
}
