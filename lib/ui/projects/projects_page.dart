import 'package:Donezo/ui/projects/daily_task_details_page.dart';
import '../shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/task.dart';
import '../home/home_view_model.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  String _formatDate(DateTime date) {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return "Today's Tasks";
    }

    return '${weekdays[date.weekday - 1]}, '
        '${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final allTasks = vm.allTasks;

    // Group tasks by date.
    final Map<DateTime, List<Task>> groupedTasks = {};

    for (final task in allTasks) {
      final date = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
      );

      groupedTasks.putIfAbsent(date, () => []);
      groupedTasks[date]!.add(task);
    }

    // Newest date first.
    final dates = groupedTasks.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    final totalTasks = allTasks.length;
    final completedTasks = allTasks.where((t) => t.done).length;
    final remainingTasks = totalTasks - completedTasks;

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: allTasks.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_open,
              size: 55,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No task history yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Your daily tasks will appear here.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const Text(
            'My Projects',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: kTextDark,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Track your daily productivity',
            style: TextStyle(color: kTextMuted),
          ),
          const SizedBox(height: 20),

          // Overall summary.
          Row(
            children: [
              _SummaryCard(
                title: 'Total Tasks',
                count: totalTasks,
                icon: Icons.task_alt,
              ),
              const SizedBox(width: 10),
              _SummaryCard(
                title: 'Completed',
                count: completedTasks,
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(width: 10),
              _SummaryCard(
                title: 'Remaining',
                count: remainingTasks,
                icon: Icons.pending_actions,
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Daily Activity',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: kTextDark,
            ),
          ),
          const SizedBox(height: 12),

          for (final date in dates)
            _DateTaskCard(
              date: date,
              dateLabel: _formatDate(date),
              tasks: groupedTasks[date]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DailyTaskDetailsPage(
                      date: date,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: kBannerBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: kGreen, size: 22),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: kTextDark,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: kTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTaskCard extends StatelessWidget {
  const _DateTaskCard({
    required this.date,
    required this.dateLabel,
    required this.tasks,
    required this.onTap,
  });

  final DateTime date;
  final String dateLabel;
  final List<Task> tasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.done).length;
    final remaining = tasks.length - completed;
    final progress = completed / tasks.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: kBannerBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_today,
                        color: kGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: kTextDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${tasks.length} tasks created • '
                                '$remaining remaining',
                            style: const TextStyle(
                              fontSize: 12,
                              color: kTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: kTextMuted,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Show all saved task names.
                for (final task in tasks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      children: [
                        Icon(
                          task.done
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 16,
                          color: task.done
                              ? kGreen
                              : kTextMuted,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: task.done
                                  ? kTextMuted
                                  : kTextDark,
                              decoration: task.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: kBannerBg,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      kGreen,
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$completed/${tasks.length} completed',
                      style: const TextStyle(
                        fontSize: 11,
                        color: kGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: kTextMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

