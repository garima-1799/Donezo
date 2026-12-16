
import 'package:flutter/material.dart';

const kMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const kWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

// DateTime(y, m, d + n) handles month/year rollover and DST safely
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// Monday of the week containing [d] (DateTime.weekday: Mon = 1 ... Sun = 7)
DateTime startOfWeek(DateTime d) => addDays(dateOnly(d), -(d.weekday - 1));

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatTime(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final m = t.minute.toString().padLeft(2, '0');
  final p = t.period == DayPeriod.am ? 'AM' : 'PM';
  return '${h.toString().padLeft(2, '0')}:$m $p';
}
