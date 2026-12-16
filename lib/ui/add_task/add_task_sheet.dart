import 'package:Donezo/data/repositories/notification_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../data/repositories/task_repository.dart';
import '../shared/widgets/widgets.dart';
import 'add_task_view_model.dart';

class AddTaskSheet extends StatelessWidget {
  const AddTaskSheet({super.key});

  /// Opens the sheet. Returns the saved task's date, or null if cancelled.
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
  }) {
    final repository = context.read<TaskRepository>();
    final notificationRepository = context.read<NotificationRepository>();    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => AddTaskViewModel(
          repository: repository,
          notificationRepository: notificationRepository,
          initialDate: initialDate,
        ),
        child: const AddTaskSheet(),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, AddTaskViewModel vm) async {
    final d = await showDatePicker(
      context: context,
      initialDate: vm.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) vm.setDate(d);
  }

  Future<void> _pickTime(BuildContext context, AddTaskViewModel vm) async {
    final t = await showTimePicker(context: context, initialTime: vm.time);
    if (t != null) vm.setTime(t);
  }

  Future<void> _save(BuildContext context, AddTaskViewModel vm) async {
    final navigator = Navigator.of(context);
    final savedDate = await vm.save();
    if (savedDate != null) navigator.pop(savedDate);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddTaskViewModel>();
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: FractionallySizedBox(
        heightFactor: 0.94,
        child: Container(
          decoration: const BoxDecoration(
            color: kBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: kTextDark),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Create Task',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: kTextDark,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: kGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'New Entry',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF3B5F3D),
                          ),
                        ),
                        const Spacer(),
                        AppPill(
                          icon: Icons.calendar_today_outlined,
                          label: vm.dateLabel,
                          background: kPillBg,
                          foreground: kTextDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          onTap: () => _pickDate(context, vm),
                        ),
                        const SizedBox(width: 8),
                        AppPill(
                          icon: Icons.schedule,
                          label: formatTime(vm.time),
                          background: kPillBg,
                          foreground: kTextDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          onTap: () => _pickTime(context, vm),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    LabeledFieldCard(
                      label: 'Task Name',
                      trailingText:
                          '${vm.title.length}/${AddTaskViewModel.maxTitle}',
                      footer: const Row(
                        children: [
                          Icon(Icons.lightbulb_outline,
                              size: 18, color: kGreen),
                          SizedBox(width: 8),
                          Text(
                            'Keep it short and actionable',
                            style: TextStyle(fontSize: 14, color: kTextMuted),
                          ),
                        ],
                      ),
                      child: AppTextField(
                        hint: 'What do you need to do?',
                        maxLength: AddTaskViewModel.maxTitle,
                        onChanged: vm.setTitle,
                      ),
                    ),
                    const SizedBox(height: 16),

                    LabeledFieldCard(
                      label: 'Description',
                      trailingText: 'Optional',
                      child: AppTextField(
                        hint: 'Add a few details...',
                        fontSize: 16,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: AddTaskViewModel.maxDescription,
                        onChanged: vm.setDescription,
                      ),
                    ),
                    const SizedBox(height: 20),

                    const TintedBanner(
                      color: Color(0xFFE6F0E6),
                      radius: 16,
                      titleSize: 16,
                      titleColor: Color(0xFF3B5F3D),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.spa_outlined, color: kGreen),
                      ),
                      title: 'Mindful Pacing',
                      message: 'Breaking tasks down into small, distinct wins '
                          'reduces anxiety and builds momentum.',
                    ),
                    const SizedBox(height: 28),

                    PrimaryButton(
                      label: 'Save Task',
                      icon: Icons.check,
                      onPressed: vm.canSave ? () => _save(context, vm) : null,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontSize: 16, color: kTextMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
