
import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/date_utils.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../core/notification/notification_service.dart';

/// Holds all Home screen state and logic. No widgets in here.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository) {
    _subscription = _repository.watchTasks().listen((tasks) {
      _tasks = tasks;
      _isLoading = false;
      notifyListeners();
    });
  }
// All tasks stored in the repository
  List<Task> get allTasks => _tasks;

// Get tasks belonging to a particular date
  List<Task> tasksForDate(DateTime date) {
    return _tasks
        .where((task) =>
    task.date.year == date.year &&
        task.date.month == date.month &&
        task.date.day == date.day)
        .toList()
      ..sort((a, b) => a.minutes.compareTo(b.minutes));
  }

  final TaskRepository _repository;
  late final StreamSubscription<List<Task>> _subscription;

  // ── state ──
  List<Task> _tasks = const [];
  bool _isLoading = true;
  final DateTime today = dateOnly(DateTime.now());
  late DateTime _selectedDate = today;
  Category? _filter; // null = no filter

  // ── read-only state exposed to the View ──
  bool get isLoading => _isLoading;
  bool get isFirstRun => !_isLoading && _tasks.isEmpty;
  DateTime get selectedDate => _selectedDate;
  Category? get filter => _filter;

  List<Task> get dayTasks => _tasks.where((t) => isSameDay(t.date, _selectedDate)).toList();

  List<Task> get visibleTasks => dayTasks
      .where((t) => _filter == null || t.category == _filter)
      .toList()
    ..sort((a, b) => a.minutes.compareTo(b.minutes));

  /// Morning / Afternoon / Evening groups (empty groups are left out).
  Map<DayPart, List<Task>> get visibleByPart {
    final visible = visibleTasks;
    return {
      for (final part in DayPart.values)
        if (visible.any((t) => t.part == part))
          part: visible.where((t) => t.part == part).toList(),
    };
  }

  int get dueCount => dayTasks.where((t) => !t.done).length;
  int get doneCount => dayTasks.length - dueCount;

  String get dateLabel {
    final prefix = isSameDay(_selectedDate, today)
        ? 'TODAY'
        : kWeekdays[_selectedDate.weekday - 1].toUpperCase();
    final month = kMonths[_selectedDate.month - 1].substring(0, 3).toUpperCase();
    return '$prefix, $month ${_selectedDate.day}';
  }
// Total completed tasks across all dates.
  int get totalCompletedTasks =>
      _tasks.where((task) => task.done).length;

// Current consecutive-day productivity streak.
  int get currentStreak {
    final completedDates = _tasks
        .where((task) => task.done)
        .map((task) => DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
    ))
        .toSet();

    var cursor = DateTime(today.year, today.month, today.day);

    // If nothing is completed today, check yesterday.
    if (!completedDates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;

    while (completedDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }
  bool hasTasksOn(DateTime d) => _tasks.any((t) => isSameDay(t.date, d));

  // ── actions called by the View ──
  void selectDate(DateTime d) {
    _selectedDate = dateOnly(d);
    notifyListeners();
  }

  void shiftWeek(int weeks) => selectDate(addDays(_selectedDate, 7 * weeks));

  void goToday() => selectDate(today);

  void setFilter(Category? c) {
    _filter = c;
    notifyListeners();
  }


  Future<void> toggleTask(String id) async {
    final task = _tasks.firstWhere((task) => task.id == id);

    await _repository.toggleDone(id);

    if (!task.done) {
      // Task was just completed.
      await NotificationService.instance.cancelReminder(
        NotificationService.notificationIdForTask(task.id),
      );
    } else {
      // Task was marked incomplete again.
      final scheduledDate = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
        task.time.hour,
        task.time.minute,
      );

      await NotificationService.instance.scheduleTaskReminder(
        id: task.id.hashCode,
        title: 'Task Reminder: ${task.title}',
        body: task.description.isNotEmpty
            ? task.description
            : 'It is time for your task!',
        scheduledDate: scheduledDate,
      );
    }
  }

  Future<void> deleteTask(String id) async {
    final task = _tasks.firstWhere((task) => task.id == id);

    await _repository.deleteTask(id);

    await NotificationService.instance.cancelReminder(
        NotificationService.notificationIdForTask(task.id)
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
