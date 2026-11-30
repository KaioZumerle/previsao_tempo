const _weekdays = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

String _two(int n) => n.toString().padLeft(2, '0');

String fmtNum(double? v, {int decimals = 0}) {
  if (v == null) return '--';
  final s = v.toStringAsFixed(decimals);
  return s == '-0' ? '0' : s;
}

String hourLabel(DateTime d) => '${_two(d.hour)}h';

String timeLabel(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String dayMonth(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

String weekdayLabel(DateTime d, DateTime today) {
  final day = DateTime(d.year, d.month, d.day);
  final t = DateTime(today.year, today.month, today.day);
  final diff = day.difference(t).inDays;
  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Amanhã';
  return _weekdays[d.weekday - 1];
}
