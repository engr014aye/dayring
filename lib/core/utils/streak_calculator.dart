class StreakCalculator {
  /// Calculates the current streak of consecutive days.
  /// Dates should be in "YYYY-MM-DD" format.
  static int calculateCurrentStreak(List<String> dateStrings) {
    if (dateStrings.isEmpty) return 0;

    // Parse, de-duplicate and sort descending (latest date first)
    final dates = dateStrings
        .map((d) => DateTime.parse(d))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = _stripTime(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    final latestDate = _stripTime(dates.first);

    // If the latest completion is before yesterday, current streak is 0
    if (latestDate.isBefore(yesterday)) {
      return 0;
    }

    int streak = 1;
    DateTime currentDate = latestDate;

    for (int i = 1; i < dates.length; i++) {
      final prevDate = _stripTime(dates[i]);
      final difference = currentDate.difference(prevDate).inDays;

      if (difference == 1) {
        streak++;
        currentDate = prevDate;
      } else if (difference > 1) {
        break; // Streak broken
      }
    }

    return streak;
  }

  /// Calculates the longest streak ever achieved.
  static int calculateLongestStreak(List<String> dateStrings) {
    if (dateStrings.isEmpty) return 0;

    // Parse, de-duplicate and sort ascending (oldest date first)
    final dates = dateStrings
        .map((d) => DateTime.parse(d))
        .toSet()
        .toList()
      ..sort((a, b) => a.compareTo(b));

    int longest = 1;
    int current = 1;
    DateTime prevDate = _stripTime(dates.first);

    for (int i = 1; i < dates.length; i++) {
      final currentDate = _stripTime(dates[i]);
      final difference = currentDate.difference(prevDate).inDays;

      if (difference == 1) {
        current++;
        if (current > longest) {
          longest = current;
        }
      } else if (difference > 1) {
        current = 1; // reset
      }
      prevDate = currentDate;
    }

    return longest;
  }

  /// Calculates the completion rate in percent over the last 30 days
  /// or total days if less than 30.
  static double calculateCompletionRate(List<String> dateStrings, DateTime createdAt) {
    if (dateStrings.isEmpty) return 0.0;

    final today = _stripTime(DateTime.now());
    final start = _stripTime(createdAt);
    final daysSinceCreation = today.difference(start).inDays + 1;
    final totalTrackedDays = daysSinceCreation > 30 ? 30 : daysSinceCreation;

    // Count unique completions in the last [totalTrackedDays] days
    final limitDate = today.subtract(Duration(days: totalTrackedDays - 1));
    final completionsInWindow = dateStrings
        .map((d) => DateTime.parse(d))
        .toSet()
        .where((d) => !d.isBefore(limitDate) && !d.isAfter(today))
        .length;

    return (completionsInWindow / totalTrackedDays) * 100;
  }

  static DateTime _stripTime(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }
}
