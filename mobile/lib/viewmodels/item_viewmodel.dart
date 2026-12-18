import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/network/api_exception.dart';
import '../data/models/pantry_item.dart';
import '../data/repositories/item_repository.dart';
import '../services/connectivity_service.dart';

class ItemViewModel extends ChangeNotifier {
  ItemViewModel(this._repository, this._connectivity) {
    _wasOnline = _connectivity.isOnline;
    _connectivity.addListener(_onConnectivityChanged);
  }

  final ItemRepository _repository;
  final ConnectivityService _connectivity;

  final StreamController<String> _messages = StreamController<String>.broadcast();
  Stream<String> get messages => _messages.stream;

  List<PantryItem> _items = [];
  String? _userId;
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _wasOnline = true;

  String _searchQuery = '';
  String? _locationFilter;
  ExpiryStatus? _statusFilter;

  List<PantryItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _connectivity.isOnline;
  int get pendingCount => _repository.pendingCount;
  DateTime? get lastSyncTime => _repository.lastSyncTime;

  String get searchQuery => _searchQuery;
  String? get locationFilter => _locationFilter;
  ExpiryStatus? get statusFilter => _statusFilter;
  bool get hasFilters =>
      _searchQuery.isNotEmpty || _locationFilter != null || _statusFilter != null;

  List<PantryItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _items.where((i) {
      if (query.isNotEmpty &&
          !i.name.toLowerCase().contains(query) &&
          !i.category.toLowerCase().contains(query)) {
        return false;
      }
      if (_locationFilter != null && i.location != _locationFilter) return false;
      if (_statusFilter != null && i.expiryStatus != _statusFilter) return false;
      return true;
    }).toList();
  }

  int get totalCount => _items.length;
  int get freshCount => _count(ExpiryStatus.fresh);
  int get expiringSoonCount => _count(ExpiryStatus.expiringSoon);
  int get expiredCount => _count(ExpiryStatus.expired);

  List<PantryItem> get useFirst =>
      _items.where((i) => i.expiryStatus != ExpiryStatus.fresh).take(5).toList();

  Map<String, int> get categoryCounts {
    final counts = <String, int>{};
    for (final i in _items) {
      counts[i.category] = (counts[i.category] ?? 0) + 1;
    }
    return counts;
  }

  PantryItem? getById(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  int _count(ExpiryStatus s) => _items.where((i) => i.expiryStatus == s).length;

  Future<void> loadItems(String userId) async {
    if (_repository.ownerId != userId) {
      await _repository.clearLocal();
      await _repository.setOwner(userId);
    }
    _userId = userId;
    _isLoading = true;
    _refreshFromLocal();

    if (isOnline) await syncNow(silent: true);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncNow({bool silent = false}) async {
    if (_isSyncing || _userId == null) return;
    if (!isOnline) {
      if (!silent) {
        _messages.add("You're offline. Changes will sync when you're back online.");
      }
      return;
    }

    _isSyncing = true;
    notifyListeners();
    try {
      final result = await _repository.sync();
      _refreshFromLocal();
      if (!silent || result.hasChanges) _messages.add(result.message);
    } on ApiException catch (e) {
      if (!silent && e.type != ApiErrorType.unauthorized) {
        _messages.add(e.isConnectionProblem
            ? 'Could not reach the server. Your changes are saved on this device.'
            : e.message);
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void _onConnectivityChanged() {
    final online = _connectivity.isOnline;
    if (online && !_wasOnline && _userId != null) {
      if (pendingCount > 0) _messages.add('Back online. Syncing your changes...');
      syncNow(silent: true);
    }
    _wasOnline = online;
    notifyListeners();
  }

  void _refreshFromLocal() {
    _items = _repository.getLocalItems();
    notifyListeners();
  }

  Future<PantryItem> addItem({
    required String name,
    required String category,
    required double quantity,
    required String unit,
    required String location,
    required DateTime expiryDate,
    String notes = '',
  }) async {
    final item = PantryItem(
      id: const Uuid().v4(), 
      name: name,
      category: category,
      quantity: quantity,
      unit: unit,
      location: location,
      expiryDate: expiryDate,
      notes: notes,
      syncStatus: SyncStatus.pendingCreate,
    );
    try {
      return await _repository.create(item, online: isOnline);
    } finally {
      _refreshFromLocal();
    }
  }

  Future<PantryItem> updateItem(PantryItem item) async {
    try {
      return await _repository.update(item, online: isOnline);
    } finally {
      _refreshFromLocal();
    }
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((i) => i.id != id).toList();
    notifyListeners();
    try {
      final reachedServer = await _repository.delete(id, online: isOnline);
      if (!reachedServer) {
        _messages.add('Deleted on this device. It will sync when you are back online.');
      }
    } on ApiException catch (e) {
      _messages.add(e.message);
    } finally {
      _refreshFromLocal();
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setLocationFilter(String? location) {
    _locationFilter = location;
    notifyListeners();
  }

  void setStatusFilter(ExpiryStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _locationFilter = null;
    _statusFilter = null;
    notifyListeners();
  }

  Future<void> reset() async {
    _userId = null;
    await _repository.clearLocal();
    await _repository.setOwner(null);
    _items = [];
    _searchQuery = '';
    _locationFilter = null;
    _statusFilter = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivity.removeListener(_onConnectivityChanged);
    _messages.close();
    super.dispose();
  }
}
