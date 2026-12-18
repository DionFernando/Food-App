import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _display = DateFormat('d MMM yyyy');
  static final DateFormat _api = DateFormat('yyyy-MM-dd');

  static String format(DateTime date) => _display.format(date);

  static String toApi(DateTime date) => _api.format(date);

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int daysFromToday(DateTime date) =>
      dateOnly(date).difference(dateOnly(DateTime.now())).inDays;

  static String expiryLabel(DateTime expiryDate) {
    final days = daysFromToday(expiryDate);
    if (days < -1) return 'Expired ${-days} days ago';
    if (days == -1) return 'Expired yesterday';
    if (days == 0) return 'Expires today';
    if (days == 1) return 'Expires tomorrow';
    return 'Expires in $days days';
  }
}
