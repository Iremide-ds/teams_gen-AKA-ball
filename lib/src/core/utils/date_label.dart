/// Short, locale-free date labels, e.g. `Tue 8 Dec 2026`.
abstract final class DateLabel {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Weekday, day, month and year, e.g. `Tue 8 Dec 2026`.
  static String format(DateTime date) =>
      '${_weekdays[date.weekday - DateTime.monday]} ${date.day} '
      '${_months[date.month - DateTime.january]} ${date.year}';
}
