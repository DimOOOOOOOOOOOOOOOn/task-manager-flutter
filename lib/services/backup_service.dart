import 'dart:convert';
import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/task.dart';

class BackupService {
  Future<String> get _backupDirectory async {
    final appDir = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${appDir.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir.path;
  }

  Future<File> exportToJson() async {
    try {
      final box = Hive.box<Task>('tasks');
      final tasks = box.values.toList();

      final data = {
        'version': '1.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'tasksCount': tasks.length,
        'tasks': tasks
            .map((task) => {
                  'title': task.title,
                  'description': task.description,
                  'dueDate': task.dueDate.toIso8601String(),
                  'priority': task.priority,
                  'isCompleted': task.isCompleted,
                  'subtasks': task.subtasks,
                })
            .toList(),
      };

      final jsonString = json.encode(data);
      final backupDir = await _backupDirectory;
      final fileName = 'backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('$backupDir/$fileName');
      await file.writeAsString(jsonString);
      return file;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> importFromJson(File file) async {
    try {
      if (!await file.exists()) {
        throw Exception('Файл backup не знайдено');
      }

      final jsonString = await file.readAsString();
      final data = json.decode(jsonString) as Map<String, dynamic>;

      final tasks = (data['tasks'] as List).map((taskJson) {
        return Task(
          title: taskJson['title'],
          description: taskJson['description'],
          dueDate: DateTime.parse(taskJson['dueDate']),
          priority: taskJson['priority'],
          isCompleted: taskJson['isCompleted'],
          subtasks: List<String>.from(taskJson['subtasks']),
        );
      }).toList();

      final box = Hive.box<Task>('tasks');
      await box.clear();
      await box.addAll(tasks);
      return tasks.length;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> autoBackup() async {
    try {
      final lastBackup = await getLastBackupDate();
      if (lastBackup != null) {
        final daysSince = DateTime.now().difference(lastBackup).inDays;
        if (daysSince < 1) return;
      }
      await exportToJson();
    } catch (e) {
      // Тихо ігноруємо помилку автобекапу
    }
  }

  Future<DateTime?> getLastBackupDate() async {
    try {
      final backups = await listBackups();
      if (backups.isEmpty) return null;
      return backups.first.lastModifiedSync();
    } catch (e) {
      return null;
    }
  }

  Future<List<File>> listBackups() async {
    try {
      final backupDir = await _backupDirectory;
      final directory = Directory(backupDir);
      final backups = <File>[];

      await for (var entity in directory.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          backups.add(entity);
        }
      }

      backups
          .sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      return backups;
    } catch (e) {
      return [];
    }
  }

  Future<void> cleanupOldBackups({int keepCount = 5}) async {
    try {
      final backups = await listBackups();
      if (backups.length > keepCount) {
        final toDelete = backups.skip(keepCount);
        for (var backup in toDelete) {
          await backup.delete();
        }
      }
    } catch (e) {
      // Тихо ігноруємо
    }
  }

  Future<int> restoreBackup(File backupFile) async {
    return await importFromJson(backupFile);
  }
}
