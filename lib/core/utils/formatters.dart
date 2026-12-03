import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(num value) => _rupiah.format(value);

  static String date(DateTime value) =>
      DateFormat('dd MMMM yyyy').format(value);

  static String shortDate(DateTime value) =>
      DateFormat('dd/MM/yyyy', 'id_ID').format(value);
}
