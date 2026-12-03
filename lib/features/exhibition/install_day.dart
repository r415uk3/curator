// An installation is planned for a day, not to a moment: the time is cut off.
DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

// 2026-12-08
String formatDay(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}
