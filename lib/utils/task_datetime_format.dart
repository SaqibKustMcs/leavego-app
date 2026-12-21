/// Helpers for displaying task date/time fields from the API.
class TaskDateTimeFormat {
  TaskDateTimeFormat._();

  /// Calendar date for task [due_date] / [start_date] — ignores UTC offset on
  /// `YYYY-MM-DD` / `YYYY-MM-DDTHH:mm:ss.sssZ` so the day does not shift.
  static DateTime? parseTaskCalendarDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    final datePart = trimmed.contains('T')
        ? trimmed.split('T').first
        : (trimmed.contains(' ') ? trimmed.split(' ').first : trimmed);
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(datePart);
    if (match != null) {
      return DateTime(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    }
    try {
      final normalized = trimmed.contains(' ') ? trimmed.replaceFirst(' ', 'T') : trimmed;
      final parsed = DateTime.parse(normalized).toLocal();
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      return null;
    }
  }

  /// Task schedule in the device's local zone (API date + separate time field).
  static DateTime? parseTaskLocalDateTime({String? date, String? time}) {
    final calendar = parseTaskCalendarDate(date);
    if (calendar == null) return null;
    final timeRaw = time?.trim();
    if (timeRaw == null || timeRaw.isEmpty) {
      return calendar;
    }
    final parts = timeRaw.split(':');
    if (parts.length < 2) return calendar;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    final second = parts.length >= 3 ? int.tryParse(parts[2]) : 0;
    if (hour == null || minute == null) return calendar;
    return DateTime(
      calendar.year,
      calendar.month,
      calendar.day,
      hour,
      minute,
      second ?? 0,
    );
  }

  static String formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final date = parseTaskCalendarDate(raw);
    if (date == null) return raw;
    return _formatYmd(date);
  }

  static String formatTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final value = raw.trim();
    final parts = value.split(':');
    if (parts.length >= 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        return _formatHourMinute(hour, minute);
      }
    }
    return value;
  }

  static String formatDateTime({String? date, String? time}) {
    final timeTrim = time?.trim() ?? '';

    if (timeTrim.isNotEmpty) {
      final local = parseTaskLocalDateTime(date: date, time: time);
      if (local != null) {
        return _formatLocalDateTime(local);
      }
    }

    if (date != null && date.trim().isNotEmpty) {
      final trimmed = date.trim();
      final hasEmbeddedTime =
          trimmed.contains('T') || RegExp(r'\d{1,2}:\d{2}').hasMatch(trimmed);
      if (hasEmbeddedTime && timeTrim.isEmpty) {
        return _formatInstant(trimmed);
      }
    }

    final formattedDate = formatDate(date);
    if (formattedDate == '-') return '-';
    return formattedDate;
  }

  /// True UTC / ISO timestamps (e.g. comments `created_at`).
  static String formatInstant(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    return _formatInstant(raw.trim());
  }

  static String _formatYmd(DateTime date) {
    const months = <String>[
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
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  static String _formatHourMinute(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  static String _formatLocalDateTime(DateTime local) {
    return '${_formatYmd(local)}, ${_formatHourMinute(local.hour, local.minute)}';
  }

  static String _formatInstant(String raw) {
    try {
      final normalized = raw.contains(' ') ? raw.replaceFirst(' ', 'T') : raw;
      final date = DateTime.parse(normalized).toLocal();
      return _formatLocalDateTime(date);
    } catch (_) {
      return raw;
    }
  }
}