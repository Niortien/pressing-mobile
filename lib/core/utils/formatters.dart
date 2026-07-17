import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _fcfa = NumberFormat.currency(
    locale: 'fr_CI',
    symbol: 'FCFA',
    decimalDigits: 0,
    customPattern: '#,##0 ¤',
  );

  static String money(num amount) => _fcfa.format(amount);

  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'fr_FR');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'fr_FR');
  static final DateFormat _time = DateFormat('HH:mm', 'fr_FR');
  static final DateFormat _full = DateFormat('EEEE d MMMM, HH:mm', 'fr_FR');

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String dayMonth(DateTime date) => _dayMonth.format(date);

  static String time(DateTime date) => _time.format(date);

  static String full(DateTime date) => _full.format(date);

  static String relative(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
    return shortDate(date);
  }

  static String phoneReadable(String e164) {
    // +2250707123456 -> +225 07 07 12 34 56
    final digits = e164.replaceAll(RegExp(r'[^0-9+]'), '');
    if (!digits.startsWith('+225') || digits.length != 14) return e164;
    final national = digits.substring(4);
    final buffer = StringBuffer('+225 ');
    for (var i = 0; i < national.length; i += 2) {
      buffer.write(national.substring(i, i + 2 > national.length ? national.length : i + 2));
      if (i + 2 < national.length) buffer.write(' ');
    }
    return buffer.toString();
  }
}
