class ActivityDay {
  final DateTime date;
  final int steps;
  const ActivityDay({required this.date, required this.steps});

  double kmForStride(double strideCm) => steps * strideCm / 100000;
}

/// Builds the last [count] days (oldest first, today last) from the
/// persisted `dailySteps` map (`yyyy-MM-dd` -> steps).
List<ActivityDay> buildLastDays(Map<String, int> dailySteps, {int count = 14, DateTime? today}) {
  final end = today ?? DateTime.now();
  final endDay = DateTime(end.year, end.month, end.day);
  String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  return List.generate(
    count,
    (i) => ActivityDay(date: endDay.subtract(Duration(days: count - 1 - i)), steps: dailySteps[key(endDay.subtract(Duration(days: count - 1 - i)))] ?? 0),
  );
}
