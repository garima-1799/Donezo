
import 'dart:async';

import '../models/task.dart';
import 'task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  final List<Task> _tasks = [];
  final _controller = StreamController<List<Task>>.broadcast();

  @override
  Stream<List<Task>> watchTasks() async* {
    yield List.unmodifiable(_tasks); // current value first
    yield* _controller.stream; // then every change
  }

  @override
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    _emit();
  }
  @override
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    _emit();
  }
  @override
  Future<void> toggleDone(String taskId) async {
    final i = _tasks.indexWhere((t) => t.id == taskId);
    if (i == -1) return;
    _tasks[i] = _tasks[i].copyWith(done: !_tasks[i].done);
    _emit();
  }

  void _emit() => _controller.add(List.unmodifiable(_tasks));

  @override
  void dispose() => _controller.close();
}
