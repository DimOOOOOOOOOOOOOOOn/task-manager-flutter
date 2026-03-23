# Task Manager 📋

Мобільний додаток для управління задачами з функцією резервного копіювання.  
Практична робота 10 — Програмування для мобільних платформ.

## Опис

Task Manager — Flutter-додаток який дозволяє:
- Створювати та керувати задачами з пріоритетами
- Додавати підзадачі до кожної задачі
- Фільтрувати задачі за пріоритетом
- Переглядати статистику виконання
- Створювати резервні копії та відновлювати дані

## Технології

| Технологія | Версія | Призначення |
|---|---|---|
| Flutter | 3.x | UI фреймворк |
| Hive | 2.2.3 | Локальна база даних |
| Hive Flutter | 1.1.0 | Інтеграція Hive з Flutter |
| Path Provider | 2.1.1 | Доступ до файлової системи |
| Build Runner | 2.4.6 | Генерація коду адаптерів |

## Структура проєкту
```
lib/
├── models/
│   ├── task.dart          # Модель задачі (HiveObject)
│   └── task.g.dart        # Згенерований адаптер
├── services/
│   ├── backup_service.dart    # Експорт/імпорт JSON
│   └── analytics_service.dart # Статистика та аналітика
├── screens/
│   ├── home_screen.dart       # Головний екран зі списком
│   ├── add_task_screen.dart   # Додавання/редагування задачі
│   ├── backup_screen.dart     # Управління backup файлами
│   └── stats_screen.dart      # Екран статистики
└── main.dart                  # Ініціалізація Hive та запуск
```

## Функціонал

### Задачі
- ✅ Створення задачі з назвою, описом, датою та пріоритетом
- ✅ Редагування існуючої задачі
- ✅ Видалення задачі
- ✅ Позначення як виконаної
- ✅ Підзадачі (список підпунктів)
- ✅ Фільтрація за пріоритетом (високий / середній / низький)
- ✅ Індикатор прострочених задач ⚠️

### Backup та відновлення
- ✅ Експорт усіх задач у JSON файл
- ✅ Імпорт та відновлення з JSON файлу
- ✅ Автоматичний backup раз на день
- ✅ Збереження до 5 останніх backup файлів
- ✅ Автоматичне видалення старих backup файлів

### Статистика
- ✅ Кількість виконаних / невиконаних задач
- ✅ Відсоток продуктивності з прогрес-баром
- ✅ Список прострочених задач
- ✅ Розподіл задач за пріоритетом
- ✅ Задачі на наступний тиждень

## Встановлення та запуск

### Вимоги
- Flutter SDK 3.0+
- Dart SDK 3.0+

### Кроки

1. Клонуй репозиторій:
```bash
git clone https://github.com/ТВІЙ_НІКНЕЙМ/task-manager-flutter.git
cd task-manager-flutter
```

2. Встанови залежності:
```bash
flutter pub get
```

3. Згенеруй Hive адаптери:
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. Запусти додаток:
```bash
flutter run
```

## Модель даних
```dart
@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0) String title;
  @HiveField(1) String description;
  @HiveField(2) DateTime dueDate;
  @HiveField(3) String priority;  // low, medium, high
  @HiveField(4) bool isCompleted;
  @HiveField(5) List<String> subtasks;
}
```

## Архітектура

Додаток використовує **Repository Pattern**:

- `BackupService` — відповідає за всі операції з файлами (export, import, auto-backup, cleanup)
- `AnalyticsService` — підраховує статистику на основі даних з Hive box
- Screens працюють напряму з Hive через `ValueListenableBuilder` для реактивного UI
