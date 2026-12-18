import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';

enum SyncStatus { synced, pendingCreate, pendingUpdate, pendingDelete }

enum ExpiryStatus { fresh, expiringSoon, expired }

class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.location,
    required this.expiryDate,
    this.notes = '',
    this.serverUpdatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final String location;
  final DateTime expiryDate;
  final String notes;

  final DateTime? serverUpdatedAt;

  final SyncStatus syncStatus;

  int get daysUntilExpiry => AppDateUtils.daysFromToday(expiryDate);

  ExpiryStatus get expiryStatus {
    final days = daysUntilExpiry;
    if (days < 0) return ExpiryStatus.expired;
    if (days <= AppConstants.expiringSoonDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.fresh;
  }

  bool get isPendingSync => syncStatus != SyncStatus.synced;

  String get quantityLabel {
    final q = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
    return '$q $unit';
  }

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Other',
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String? ?? 'pcs',
        location: json['location'] as String? ?? 'Pantry',
        expiryDate: DateTime.parse(json['expiryDate'] as String).toLocal(),
        notes: json['notes'] as String? ?? '',
        serverUpdatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        syncStatus: SyncStatus.synced,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'location': location,
        'expiryDate': AppDateUtils.toApi(expiryDate),
        'notes': notes,
        if (serverUpdatedAt != null)
          'lastSyncedAt': serverUpdatedAt!.toUtc().toIso8601String(),
      };

  factory PantryItem.fromMap(Map<String, dynamic> map) => PantryItem(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        unit: map['unit'] as String,
        location: map['location'] as String,
        expiryDate: DateTime.parse(map['expiryDate'] as String),
        notes: map['notes'] as String? ?? '',
        serverUpdatedAt: map['serverUpdatedAt'] != null
            ? DateTime.parse(map['serverUpdatedAt'] as String)
            : null,
        syncStatus: SyncStatus.values.byName(map['syncStatus'] as String),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'location': location,
        'expiryDate': expiryDate.toIso8601String(),
        'notes': notes,
        'serverUpdatedAt': serverUpdatedAt?.toIso8601String(),
        'syncStatus': syncStatus.name,
      };

  PantryItem copyWith({
    String? name,
    String? category,
    double? quantity,
    String? unit,
    String? location,
    DateTime? expiryDate,
    String? notes,
    DateTime? serverUpdatedAt,
    SyncStatus? syncStatus,
  }) =>
      PantryItem(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        location: location ?? this.location,
        expiryDate: expiryDate ?? this.expiryDate,
        notes: notes ?? this.notes,
        serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
}
