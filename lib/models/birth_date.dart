class BirthDate {
  const BirthDate({this.year, this.month, this.day});

  final int? year;
  final int? month;
  final int? day;

  static const minimumAge = 18;

  bool get isComplete => year != null && month != null && day != null;

  /// Falls back to the longest possible month while the date is incomplete.
  int get daysInMonth =>
      month == null ? 31 : DateTime(year ?? 2000, month! + 1, 0).day;

  /// Clears the day when it does not exist in the new month, rather than
  /// silently changing the date the user entered.
  BirthDate copyWith({int? year, int? month, int? day}) {
    final next = BirthDate(
      year: year ?? this.year,
      month: month ?? this.month,
      day: day ?? this.day,
    );
    return (next.day ?? 0) > next.daysInMonth
        ? BirthDate(year: next.year, month: next.month)
        : next;
  }

  bool isAdult(DateTime today) =>
      isComplete && !today.isBefore(DateTime(year! + minimumAge, month!, day!));

  bool isUnderage(DateTime today) => isComplete && !isAdult(today);
}
