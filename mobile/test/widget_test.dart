import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/data/models/pantry_item.dart';

PantryItem _itemExpiringIn(int days) => PantryItem(
      id: 'test-id',
      name: 'Milk',
      category: 'Dairy',
      quantity: 2,
      unit: 'l',
      location: 'Fridge',
      expiryDate: DateTime.now().add(Duration(days: days)),
    );

void main() {
  group('Validators', () {
    test('rejects an empty item name', () {
      expect(Validators.name(''), isNotNull);
    });

    test('accepts a valid email and rejects an invalid one', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
    });

    test('rejects a password shorter than 6 characters', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
    });

    test('rejects negative and non-numeric quantities', () {
      expect(Validators.quantity('-1'), isNotNull);
      expect(Validators.quantity('abc'), isNotNull);
      expect(Validators.quantity('2.5'), isNull);
    });
  });

  group('PantryItem expiry status', () {
    test('an item expiring in 10 days is fresh', () {
      expect(_itemExpiringIn(10).expiryStatus, ExpiryStatus.fresh);
    });

    test('an item expiring in 2 days is expiring soon', () {
      expect(_itemExpiringIn(2).expiryStatus, ExpiryStatus.expiringSoon);
    });

    test('an item that expired yesterday is expired', () {
      expect(_itemExpiringIn(-1).expiryStatus, ExpiryStatus.expired);
    });
  });

  group('PantryItem storage', () {
    test('survives saving to and loading from local storage', () {
      final item = _itemExpiringIn(5).copyWith(syncStatus: SyncStatus.pendingCreate);
      final restored = PantryItem.fromMap(item.toMap());
      expect(restored.name, item.name);
      expect(restored.quantity, item.quantity);
      expect(restored.syncStatus, SyncStatus.pendingCreate);
    });

    test('shows whole-number quantities without decimals', () {
      expect(_itemExpiringIn(5).quantityLabel, '2 l');
    });
  });
}
