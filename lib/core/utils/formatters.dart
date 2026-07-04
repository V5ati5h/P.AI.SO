import 'package:intl/intl.dart';

class Formatters {
  static final _currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _timeFormat = DateFormat('hh:mm a');

  static String currency(double amount) => _currencyFormat.format(amount);

  static String date(DateTime dt) => _dateFormat.format(dt);

  static String time(DateTime dt) => _timeFormat.format(dt);

  static String dateTime(DateTime dt) => '${date(dt)} ${time(dt)}';

  static String monthYear(DateTime dt) => DateFormat('MMM yyyy').format(dt);

  static String dayMonth(DateTime dt) => DateFormat('dd MMM').format(dt);
}
