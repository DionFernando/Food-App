class AppConstants {
  AppConstants._();

  static const String baseUrl = 'http://10.0.2.2:5000/api';

  static const String itemsBox = 'pantry_items';
  static const String metaBox = 'app_meta';

  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';

  static const int expiringSoonDays = 3;

  static const List<String> categories = [
    'Dairy', 'Meat & Fish', 'Vegetables', 'Fruits', 'Grains & Bakery',
    'Spices', 'Beverages', 'Snacks', 'Other',
  ];
  static const List<String> units = ['pcs', 'g', 'kg', 'ml', 'l', 'pack'];
  static const List<String> locations = ['Fridge', 'Freezer', 'Pantry'];
}
