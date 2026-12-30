class DurationFormatter {
  DurationFormatter._();

  static String format(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  /// Formats a [DateTime] as `dd/MM/yyyy • hh:mm ص` / `م` (12-hour clock).
  static String formatDateTime(DateTime dt) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final day = twoDigits(dt.day);
    final month = twoDigits(dt.month);
    final year = dt.year.toString().padLeft(4, '0');
    final isPm = dt.hour >= 12;
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hour = twoDigits(hour12);
    final minute = twoDigits(dt.minute);
    final period = isPm ? 'م' : 'ص';
    return '$day/$month/$year • $hour:$minute $period';
  }

  /// Formats a [DateTime] as `dd/MM` for compact chart axes.
  static String formatShortDate(DateTime dt) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(dt.day)}/${twoDigits(dt.month)}';
  }
}