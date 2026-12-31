import 'package:intl/intl.dart';

final numberFormat = NumberFormat('#,##0');

String fmtKm(double km) => km.toStringAsFixed(1);

String fmtInt(int v) => numberFormat.format(v);

String fmtDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

