import 'package:intl/intl.dart';

final _euros = NumberFormat.currency(locale: 'es_ES', symbol: '€');

String euros(double v) => _euros.format(v);

const nombresMes = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];