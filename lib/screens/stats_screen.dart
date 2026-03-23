import 'package:flutter/material.dart';
import '../services/analytics_service.dart';
import '../models/task.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final stats = analytics.getCompletionStats();
    final productivity = analytics.getProductivity();
    final overdue = analytics.getOverdueTasks();
    final priorityStats = analytics.getPriorityStats();
    final weekly = analytics.getWeeklyTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Картки з цифрами
          Row(
            children: [
              _StatCard('Всього', stats['total'].toString(), Colors.blue),
              const SizedBox(width: 8),
              _StatCard(
                'Виконано',
                stats['completed'].toString(),
                Colors.green,
              ),
              const SizedBox(width: 8),
              _StatCard(
                'В процесі',
                stats['pending'].toString(),
                Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Прогрес-бар продуктивності
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Продуктивність',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: productivity / 100,
                    backgroundColor: Colors.grey[200],
                    color: Colors.green,
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${productivity.toStringAsFixed(1)}% задач виконано',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Прострочені задачі
          if (overdue.isNotEmpty) ...[
            Card(
              color: Colors.red[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Прострочені задачі (${overdue.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...overdue.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 6,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t.title)),
                            Text(
                              '${t.dueDate.day}.${t.dueDate.month}',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // За пріоритетом
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'За пріоритетом',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _PriorityRow(
                    'Високий',
                    priorityStats['high'] ?? 0,
                    Colors.red,
                  ),
                  _PriorityRow(
                    'Середній',
                    priorityStats['medium'] ?? 0,
                    Colors.orange,
                  ),
                  _PriorityRow(
                    'Низький',
                    priorityStats['low'] ?? 0,
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Задачі на тиждень
          if (weekly.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'На наступний тиждень',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...weekly.map(
                      (t) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: t.priority == 'high'
                              ? Colors.red
                              : Colors.indigo,
                        ),
                        title: Text(t.title),
                        trailing: Text(
                          '${t.dueDate.day}.${t.dueDate.month}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Маленька картка зі статистикою
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Рядок пріоритету з кольоровою смужкою
class _PriorityRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _PriorityRow(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text('$count задач', style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
