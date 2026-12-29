const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// [weekday] uses DateTime's numbering, where Monday is 1.
String weekdayName(int weekday) => _weekdays[weekday - 1];
String weekdayShort(int weekday) => weekdayName(weekday).substring(0, 3);
String monthName(int month) => _months[month - 1];
String monthShort(int month) => monthName(month).substring(0, 3);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days, d.hour, d.minute);
bool isSameDay(DateTime a, DateTime b) => dateOnly(a) == dateOnly(b);

/// Whole calendar days. UTC avoids 23 and 25 hour days at clock changes.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// "Apr 17"
String formatMonthDay(DateTime d) => '${monthShort(d.month)} ${d.day}';

/// "Thu, Apr 17, 2025"
String formatDate(DateTime d) =>
    '${weekdayShort(d.weekday)}, ${formatMonthDay(d)}, ${d.year}';

/// "9:00 AM"
String formatTime(int hour, int minute) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:${minute.toString().padLeft(2, '0')} ${hour < 12 ? 'AM' : 'PM'}';
}

/// "Today", "Tomorrow" or "Thu, Apr 17".
String formatRelativeDay(DateTime d, DateTime today) =>
    switch (daysBetween(today, d)) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ => '${weekdayShort(d.weekday)}, ${formatMonthDay(d)}',
    };

/// "10:30 – 11:00 AM"
String formatTimeRange(DateTime start, DateTime end) {
  final from = formatTime(start.hour, start.minute);
  final to = formatTime(end.hour, end.minute);
  final sameHalf = (start.hour < 12) == (end.hour < 12);
  return '${sameHalf ? from.substring(0, from.length - 3) : from} – $to';
}

/// "today at 9:00 AM", for the middle of a sentence.
String formatMoment(DateTime d, DateTime today) {
  final day = switch (daysBetween(today, d)) {
    0 => 'today',
    1 => 'tomorrow',
    _ => formatRelativeDay(d, today),
  };
  return '$day at ${formatTime(d.hour, d.minute)}';
}

/// "42 min ago", "3 h ago" or "Thu, Apr 17".
String formatAgo(DateTime time, DateTime now) {
  final passed = now.difference(time);
  if (passed.inMinutes < 1) return 'Just now';
  if (passed.inMinutes < 60) return '${passed.inMinutes} min ago';
  if (passed.inHours < 24) return '${passed.inHours} h ago';
  return '${weekdayShort(time.weekday)}, ${formatMonthDay(time)}';
}
