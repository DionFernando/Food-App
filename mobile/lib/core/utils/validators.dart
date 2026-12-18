class Validators {
  Validators._();

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    final error = required(value, 'Name');
    if (error != null) return error;
    if (value!.trim().length > 60) return 'Name must be 60 characters or fewer';
    return null;
  }

  static String? email(String? value) {
    final error = required(value, 'Email');
    if (error != null) return error;
    final pattern = RegExp(r'^\S+@\S+\.\S+$');
    if (!pattern.hasMatch(value!.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final error = required(value, 'Password');
    if (error != null) return error;
    if (value!.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? quantity(String? value) {
    final error = required(value, 'Quantity');
    if (error != null) return error;
    final number = double.tryParse(value!.trim());
    if (number == null) return 'Enter a valid number';
    if (number < 0) return 'Quantity cannot be negative';
    return null;
  }

  static String? notes(String? value) {
    if (value != null && value.length > 200) return 'Notes must be 200 characters or fewer';
    return null;
  }
}
