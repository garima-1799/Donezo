
import 'package:flutter/material.dart';

import '../../core/date_utils.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../core/notification/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/notification_history.dart';
import '../../data/repositories/notification_repository.dart';

class AddTaskViewModel extends ChangeNotifier {
  AddTaskViewModel({
    required TaskRepository repository,
    required NotificationRepository notificationRepository,
    required DateTime initialDate,
  })  : _repository = repository,
        _notificationRepository = notificationRepository,
        _date = dateOnly(initialDate),
        _time = TimeOfDay.now();

  final TaskRepository _repository;
  final NotificationRepository _notificationRepository;

  static const maxTitle = 80;
  static const maxDescription = 300;

  String _title = '';
  String _description = '';
  DateTime _date;
  TimeOfDay _time;
  bool _isSaving = false;

  String get title => _title;
  String get description => _description;
  DateTime get date => _date;
  TimeOfDay get time => _time;

  bool get canSave => _title.trim().isNotEmpty && !_isSaving;

  String get dateLabel => isSameDay(_date, dateOnly(DateTime.now()))
      ? 'Today'
      : '${kMonths[_date.month - 1].substring(0, 3)} ${_date.day}';

  void setTitle(String v) {
    _title = v;
    notifyListeners();
  }

  void setDescription(String v) {
    _description = v;
    notifyListeners();
  }

  void setDate(DateTime d) {
    _date = dateOnly(d);
    notifyListeners();
  }

  void setTime(TimeOfDay t) {
    _time = t;
    notifyListeners();
  }

  /// Saves the task. Returns the task's date (so Home can jump to it),
  /// or null if the form isn't valid.

  Future<DateTime?> save() async {
    if (!canSave) return null;

    _isSaving = true;
    notifyListeners();

    try {
      final task = Task(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.trim(),
        description: _description.trim(),
        time: _time,
        date: _date,
      );

      await _repository.addTask(task);

      final preferences = await SharedPreferences.getInstance();
      final notificationsEnabled =
          preferences.getBool('notifications_enabled') ?? true;

      final scheduledAt = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
        task.time.hour,
        task.time.minute,
      );

      if (notificationsEnabled && scheduledAt.isAfter(DateTime.now())) {
        final notificationId =
        NotificationService.notificationIdForTask(task.id);

        final title = 'Task Reminder: ${task.title}';
        final message = task.description.isNotEmpty
            ? task.description
            : 'It is time for your task!';

        await NotificationService.instance.scheduleTaskReminder(
          id: notificationId,
          title: title,
          body: message,
          scheduledDate: scheduledAt,
        );

        await _notificationRepository.saveScheduledReminder(
          NotificationHistory(
            taskId: task.id,
            title: title,
            message: message,
            scheduledAt: scheduledAt,
            status: 'scheduled',
          ),
        );
      }

      return _date;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
