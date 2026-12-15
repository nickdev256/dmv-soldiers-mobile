/// One DMV Soldiers game, upcoming or finished.
///
/// Fill these from Supabase. A game with both scores set counts as a
/// result; otherwise it shows on the schedule.
class Game {
  const Game({
    required this.opponent,
    required this.tipOff,
    required this.venue,
    this.isHome = true,
    this.dmvScore,
    this.opponentScore,
    this.ticketUrl,
    this.liveUrl,
  });

  final String opponent;

  /// Date and time of tip-off.
  final DateTime tipOff;
  final String venue;
  final bool isHome;
  final int? dmvScore;
  final int? opponentScore;
  final String? ticketUrl;
  final String? liveUrl;

  bool get isFinal => dmvScore != null && opponentScore != null;
  bool get isWin => isFinal && dmvScore! > opponentScore!;
}

/// Small date and time labels used across the games screens.
abstract final class GameFormat {
  static const _months = [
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
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// "DECEMBER 2026"
  static String monthYear(DateTime d) =>
      '${_months[d.month - 1].toUpperCase()} ${d.year}';

  /// "DEC"
  static String shortMonth(DateTime d) =>
      _months[d.month - 1].substring(0, 3).toUpperCase();

  /// "FRI"
  static String shortDay(DateTime d) =>
      _days[d.weekday - 1].substring(0, 3).toUpperCase();

  /// "Fri, Dec 18"
  static String shortDate(DateTime d) =>
      '${_days[d.weekday - 1].substring(0, 3)}, '
      '${_months[d.month - 1].substring(0, 3)} ${d.day}';

  /// "Friday, December 18, 2026" (US order)
  static String longDate(DateTime d) =>
      '${_days[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// "7:30 PM"
  static String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }
}
