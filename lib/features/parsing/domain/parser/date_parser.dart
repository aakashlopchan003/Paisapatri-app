/// Finds the date and time written in a message.
/// Ported from `extract_date` in parser_v3.py (DEC-26).
/// Dates are read as day/month. Bikram Sambat dates are not handled.
library;

const _time = r'[ T](\d{2}):(\d{2}):(\d{2})\b';
const _timeNoSeconds = r'[ T](\d{2}):(\d{2})(?!:?\d)';

/// Each format with the groups that hold the year, month and day.
/// Formats with a time come first.
final _formats = [
  (RegExp(r'\b(\d{2})/(\d{2})/(\d{4})' + _time), 3, 2, 1),
  (RegExp(r'\b(\d{2})/(\d{2})/(\d{4})' + _timeNoSeconds), 3, 2, 1),
  (
    RegExp(r'\b(\d{2})-([A-Za-z]{3})-(\d{4}) (\d{2}):(\d{2}):(\d{2})\b'),
    3,
    2,
    1,
  ),
  (RegExp(r'\b(\d{4})-(\d{2})-(\d{2})' + _time), 1, 2, 3),
  (RegExp(r'\b(\d{4})-(\d{2})-(\d{2})' + _timeNoSeconds), 1, 2, 3),
  (RegExp(r'\b(\d{4})-(\d{2})-(\d{2})\b'), 1, 2, 3),
  (RegExp(r'\b(\d{2})/(\d{2})/(\d{4})\b'), 3, 2, 1),
  (RegExp(r'\b(\d{2})/(\d{2})/(\d{2})(?!\d)'), 3, 2, 1),
];

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

/// The first real date in the text, or null.
DateTime? extractDate(String text) {
  for (final (pattern, yearGroup, monthGroup, dayGroup) in _formats) {
    for (final match in pattern.allMatches(text)) {
      final yearText = match[yearGroup]!;
      var year = int.parse(yearText);
      if (yearText.length == 2) year += year <= 68 ? 2000 : 1900;

      final monthText = match[monthGroup]!;
      final month =
          int.tryParse(monthText) ??
          _months.indexOf(monthText.toLowerCase()) + 1;
      final day = int.parse(match[dayGroup]!);

      int part(int group) =>
          match.groupCount >= group ? int.parse(match[group]!) : 0;
      final hour = part(4), minute = part(5), second = part(6);

      if (year < 2000 || year > 2100) continue;
      if (hour > 23 || minute > 59 || second > 59) continue;
      final date = DateTime(year, month, day, hour, minute, second);
      // DateTime turns 31 February into March, so check nothing moved.
      if (date.month != month || date.day != day) continue;
      return date;
    }
  }
  return null;
}
