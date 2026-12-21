import 'package:flutter_test/flutter_test.dart';
import 'package:leavego_app/utils/task_datetime_format.dart';

void main() {
  group('TaskDateTimeFormat', () {
    test('keeps calendar day when due_date is UTC midnight', () {
      final date = TaskDateTimeFormat.parseTaskCalendarDate('2026-10-12T00:00:00.000000Z');
      expect(date, DateTime(2026, 10, 12));
      expect(TaskDateTimeFormat.formatDate('2026-10-12T00:00:00.000000Z'), '12 Oct 2026');
    });

    test('combines date and time as local wall clock', () {
      final local = TaskDateTimeFormat.parseTaskLocalDateTime(
        date: '2026-10-12T00:00:00.000000Z',
        time: '17:22:00',
      );
      expect(local, DateTime(2026, 10, 12, 17, 22));
      expect(
        TaskDateTimeFormat.formatDateTime(
          date: '2026-10-12T00:00:00.000000Z',
          time: '17:22:00',
        ),
        '12 Oct 2026, 05:22 PM',
      );
    });

    test('converts true instants to local for comments', () {
      final formatted = TaskDateTimeFormat.formatInstant('2026-10-12T07:22:49.000000Z');
      final expected = DateTime.parse('2026-10-12T07:22:49.000000Z').toLocal();
      expect(
        formatted,
        '${expected.day.toString().padLeft(2, '0')} Oct 2026, '
        '${expected.hour == 0 ? 12 : (expected.hour > 12 ? expected.hour - 12 : expected.hour).toString().padLeft(2, '0')}:'
        '${expected.minute.toString().padLeft(2, '0')} ${expected.hour >= 12 ? 'PM' : 'AM'}',
      );
    });
  });
}