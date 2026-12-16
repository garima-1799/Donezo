import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../add_task/add_task_sheet.dart';
import '../shared/widgets/widgets.dart';
import 'home_view_model.dart';
import 'widgets/clipboard_illustration.dart';
import 'widgets/filter_chips.dart';
import 'widgets/part_label.dart';
import 'widgets/progress_banner.dart';
import 'widgets/task_tile.dart';
import 'widgets/week_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _openAddTask(BuildContext context) async {
    final vm = context.read<HomeViewModel>();
    final savedDate =
        await AddTaskSheet.show(context, initialDate: vm.selectedDate);
    if (savedDate != null) vm.selectDate(savedDate); // jump to the saved day
  }
  Future<void> _confirmDelete(
      BuildContext context,
      String id,
      String title,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task?'),
          content: Text(
            'Are you sure you want to delete "$title"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await context.read<HomeViewModel>().deleteTask(id);
    }
  }
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final dayTasks = vm.dayTasks;
    final visible = vm.visibleTasks;
    final sections = vm.visibleByPart;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                vm.dateLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: kTextMuted,
                ),
              ),
              AppPill(
                label: '${vm.dueCount} Due',
                background: kBannerBg,
                foreground: kGreen,
                showDot: true,
                fontSize: 14,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Stay productive today!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),

          // Always show calendar, even when there are no tasks
          WeekCard(
            selected: vm.selectedDate,
            today: vm.today,
            hasTasks: vm.hasTasksOn,
            onSelect: vm.selectDate,
            onPrevWeek: () => vm.shiftWeek(-1),
            onNextWeek: () => vm.shiftWeek(1),
            onToday: vm.goToday,
          ),

          const SizedBox(height: 16),

          FilterChips(selected: vm.filter, onChanged: vm.setFilter),
          const SizedBox(height: 16),

          if (dayTasks.isNotEmpty) ...[
            ProgressBanner(done: vm.doneCount, total: dayTasks.length),
            const SizedBox(height: 24),
          ],

          if (visible.isEmpty)
            EmptyState(
              illustration: const ClipboardIllustration(),
              title: 'No tasks yet!',
              message: 'Add your first task and get started.',
              actionLabel: 'Add Task',
              actionIcon: Icons.add,
              onAction: () => _openAddTask(context),
            )
          else ...[
            SectionHeader(
              title: 'Scheduled Tasks',
              trailing: AppPill(
                label: '${visible.length} tasks',
                background: kPillBg,
                foreground: kTextMuted,
              ),
            ),
            const SizedBox(height: 12),
            for (final entry in sections.entries) ...[
              PartLabel(part: entry.key),
              const SizedBox(height: 8),
              for (final t in entry.value) ...[
                Row(
                  children: [
                    Expanded(
                      child: TaskTile(
                        task: t,
                        onToggle: () => vm.toggleTask(t.id),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _confirmDelete(context, t.id, t.title);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      tooltip: 'Delete task',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTask(context),
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}
