import 'package:hive/hive.dart';
import '../models/task.dart';

class AnalyticsService {
  Box<Task> get _box => Hive.box<Task>('tasks');

  // Статистика виконання: всього / виконано / в процесі
  Map<String, int> getCompletionStats() {
    final tasks = _box.values.toList();
    return {
      'total': tasks.length,
      'completed': tasks.where((t) => t.isCompleted).length,
      'pending': tasks.where((t) => !t.isCompleted).length,
    };
  }

  // Відсоток виконання
  double getProductivity() {
    final tasks = _box.values.toList();
    if (tasks.isEmpty) return 0.0;
    final completed = tasks.where((t) => t.isCompleted).length;
    return (completed / tasks.length) * 100;
  }

  // Прострочені задачі (дата минула, але не виконано)
  List<Task> getOverdueTasks() {
    final now = DateTime.now();
    return _box.values
        .where((task) => !task.isCompleted && task.dueDate.isBefore(now))
        .toList();
  }

  // Статистика за пріоритетом
  Map<String, int> getPriorityStats() {
    final tasks = _box.values.toList();
    final stats = <String, int>{};
    for (var task in tasks) {
      stats[task.priority] = (stats[task.priority] ?? 0) + 1;
    }
    return stats;
  }

  // Задачі на найближчий тиждень
  List<Task> getWeeklyTasks() {
    final now = DateTime.now();
    final weekEnd = now.add(const Duration(days: 7));
    return _box.values
        .where(
          (task) =>
              !task.isCompleted &&
              task.dueDate.isAfter(now) &&
              task.dueDate.isBefore(weekEnd),
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }
}
