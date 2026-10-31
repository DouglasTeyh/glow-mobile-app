import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
  );
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');

  static String currencyFromCents(int cents) => _currency.format(cents / 100);

  static String date(DateTime value) => _date.format(value);

  static String time(DateTime value) => _time.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  static String duration(int minutes) {
    if (minutes < 60) return '${minutes}min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '${hours}h' : '${hours}h ${rest}min';
  }
}
