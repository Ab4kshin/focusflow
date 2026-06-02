class TimeFormatter {
  /// Formats duration in seconds to MM:SS format
  static String formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// Formats duration in minutes to human-readable format
  /// Examples: "25 min", "1h 30min", "2h"
  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (remainingMinutes == 0) {
      return '${hours}h';
    }

    return '${hours}h ${remainingMinutes}min';
  }

  /// Formats duration in seconds to human-readable format
  static String formatDurationFromSeconds(int seconds) {
    final minutes = seconds ~/ 60;
    return formatDuration(minutes);
  }

  /// Formats time of day to HH:MM format
  static String formatTimeOfDay(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Formats date to readable format
  /// Examples: "Today", "Yesterday", "Jan 15", "Jan 15, 2024"
  static String formatDate(DateTime date, {bool includeYear = false}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    }

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final monthStr = months[date.month - 1];
    final dayStr = date.day.toString();

    if (includeYear || date.year != now.year) {
      return '$monthStr $dayStr, ${date.year}';
    }

    return '$monthStr $dayStr';
  }

  /// Formats date range
  static String formatDateRange(DateTime start, DateTime end) {
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  /// Gets relative time string
  /// Examples: "Just now", "5 min ago", "2 hours ago", "Yesterday"
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes min ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDate(dateTime);
    }
  }

  /// Converts minutes to seconds
  static int minutesToSeconds(int minutes) {
    return minutes * 60;
  }

  /// Converts seconds to minutes (rounded)
  static int secondsToMinutes(int seconds) {
    return (seconds / 60).round();
  }
}
