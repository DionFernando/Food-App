import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2E7D32); 
  static const Color secondary = Color(0xFFFFB300);
  static const Color background = Color(0xFFF6F8F5);

  static const Color fresh = Color(0xFF388E3C);
  static const Color expiringSoon = Color(0xFFF57C00);
  static const Color expired = Color(0xFFD32F2F);
}

class AppIcons {
  AppIcons._();

  static const Map<String, IconData> category = {
    'Dairy': Icons.local_drink,
    'Meat & Fish': Icons.set_meal,
    'Vegetables': Icons.eco,
    'Fruits': Icons.local_florist,
    'Grains & Bakery': Icons.breakfast_dining,
    'Spices': Icons.whatshot,
    'Beverages': Icons.local_cafe,
    'Snacks': Icons.fastfood,
    'Other': Icons.category,
  };

  static const Map<String, IconData> location = {
    'Fridge': Icons.kitchen,
    'Freezer': Icons.ac_unit,
    'Pantry': Icons.inventory_2,
  };

  static IconData forCategory(String c) => category[c] ?? Icons.category;
  static IconData forLocation(String l) => location[l] ?? Icons.inventory_2;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
