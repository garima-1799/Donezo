
import 'dart:async';

import 'package:flutter/material.dart' as flutter;
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/task.dart';
import 'task_repository.dart';

class SqfliteTaskRepository implements TaskRepository {
  SqfliteTaskRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  final StreamController<List<Task>> _controller =
  StreamController<List<Task>>.broadcast();

  Future<Database> get _db => _appDatabase.database;

  @override
  Stream<List<Task>> watchTasks() {
    return Stream.multi((controller) async {
      // Listen for changes before loading the initial data.
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
      );

      controller.onCancel = subscription.cancel;

      try {
        controller.add(await _getAllTasks());
      } catch (error, stackTrace) {
        controller.addError(error, stackTrace);
      }
    });
  }

  Future<List<Task>> _getAllTasks() async {
    final db = await _db;

    final result = await db.query(
      'tasks',
      orderBy: 'date ASC, hour ASC, minute ASC',
    );

    return result.map(_mapToTask).toList();
  }

  Task _mapToTask(Map<String, Object?> row) {
    Category? category;

    final categoryName = row['category'] as String?;

    if (categoryName != null) {
      for (final value in Category.values) {
        if (value.name == categoryName) {
          category = value;
          break;
        }
      }
    }

    return Task(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      time: flutter.TimeOfDay(
        hour: row['hour'] as int,
        minute: row['minute'] as int,
      ),
      date: DateTime.parse(row['date'] as String),
      category: category,
      done: (row['done'] as int) == 1,
    );
  }

  Map<String, Object?> _mapToDatabase(Task task) {
    final date =
        '${task.date.year.toString().padLeft(4, '0')}-'
        '${task.date.month.toString().padLeft(2, '0')}-'
        '${task.date.day.toString().padLeft(2, '0')}';

    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'hour': task.time.hour,
      'minute': task.time.minute,
      'date': date,
      'category': task.category?.name,
      'done': task.done ? 1 : 0,
    };
  }

  @override
  Future<void> addTask(Task task) async {
    final db = await _db;

    await db.insert(
      'tasks',
      _mapToDatabase(task),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    await _emit();
  }
  @override
  Future<void> deleteTask(String taskId) async {
    final db = await _db;

    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );

    await _emit();
  }
  @override
  Future<void> toggleDone(String taskId) async {
    final db = await _db;

    await db.transaction((txn) async {
      final result = await txn.query(
        'tasks',
        columns: ['done'],
        where: 'id = ?',
        whereArgs: [taskId],
        limit: 1,
      );

      if (result.isEmpty) return;

      final currentDone = result.first['done'] as int;
      final newDone = currentDone == 1 ? 0 : 1;

      await txn.update(
        'tasks',
        {'done': newDone},
        where: 'id = ?',
        whereArgs: [taskId],
      );
    });

    await _emit();
  }

  Future<void> _emit() async {
    if (_controller.isClosed) return;

    final tasks = await _getAllTasks();

    if (!_controller.isClosed) {
      _controller.add(List.unmodifiable(tasks));
    }
  }

  @override
  void dispose() {
    _controller.close();
  }
}
