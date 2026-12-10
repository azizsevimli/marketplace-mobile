enum StatsPeriod {
  today('today', 'Bugün'),
  week('7d', '7 Gün'),
  month('30d', '30 Gün'),
  year('year', 'Bu Yıl');

  final String value;
  final String label;

  const StatsPeriod(this.value, this.label);
}
