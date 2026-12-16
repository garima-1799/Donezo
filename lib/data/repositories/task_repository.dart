
import '../models/task.dart';

/// The ViewModels only know this interface.
/// Today: in-memory. Later: a Firestore implementation, with zero UI changes.
abstract class TaskRepository {
  Stream<List<Task>> watchTasks();
  Future<void> addTask(Task task);
  Future<void> toggleDone(String taskId);
  Future<void> deleteTask(String taskId);
  void dispose();
}
