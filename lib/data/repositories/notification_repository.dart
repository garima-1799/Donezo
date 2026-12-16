
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/notification_history.dart';

class NotificationRepository {
  NotificationRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _db => _appDatabase.database;

  Future<void> addNotification(NotificationHistory notification) async {
    final db = await _db;

    await db.insert(
      'notification_history',
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NotificationHistory>> getNotifications() async {
    final db = await _db;

    final result = await db.query(
      'notification_history',
      orderBy: 'scheduled_at DESC',
    );

    return result.map(NotificationHistory.fromMap).toList();
  }

  Future<void> markAsRead(int id) async {
    final db = await _db;

    await db.update(
      'notification_history',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteNotification(int id) async {
    final db = await _db;

    await db.delete(
      'notification_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<void> saveScheduledReminder(NotificationHistory notification) async {
    final db = await _db;

    final updated = await db.update(
      'notification_history',
      notification.toMap(),
      where: "task_id = ? AND status = 'scheduled'",
      whereArgs: [notification.taskId],
    );

    if (updated == 0) {
      await db.insert(
        'notification_history',
        notification.toMap(),
      );
    }
  }

  Future<void> clearHistory() async {
    final db = await _db;
    await db.delete('notification_history');
  }
}
