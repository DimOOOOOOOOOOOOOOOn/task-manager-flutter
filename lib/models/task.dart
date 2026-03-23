import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  DateTime dueDate;

  @HiveField(3)
  String priority; // low, medium, high

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  List<String> subtasks;

  Task({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
    List<String>? subtasks,
  }) : subtasks = subtasks ?? [];
}
