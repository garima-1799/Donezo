import 'package:flutter/material.dart';

import '../../../core/date_utils.dart';
import '../../../core/theme.dart';
import '../../shared/widgets/widgets.dart';

class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.selected,
    required this.today,
    required this.hasTasks,
    required this.onSelect,
    required this.onPrevWeek,
    required this.onNextWeek,
    required this.onToday,
  });

  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime) hasTasks;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPrevWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onToday;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onSelect(picked);
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = startOfWeek(selected);
    final days = List.generate(7, (i) => addDays(weekStart, i));

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: () => _pickDate(context), // jump to any date
                        child: Text(
                          '${kMonths[selected.month - 1]} ${selected.year}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppPill(
                      label: 'Today',
                      background: kBannerBg,
                      foreground: kGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      onTap: onToday,
                    ),
                  ],
                ),
              ),
              RoundIconButton(icon: Icons.chevron_left, onTap: onPrevWeek),
              const SizedBox(width: 8),
              RoundIconButton(icon: Icons.chevron_right, onTap: onNextWeek),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: DayItem(
                    label: kWeekdays[d.weekday - 1],
                    date: d.day,
                    isSelected: isSameDay(d, selected),
                    isToday: isSameDay(d, today),
                    hasTasks: hasTasks(d),
                    onTap: () => onSelect(d),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class DayItem extends StatelessWidget {
  const DayItem({
    super.key,
    required this.label,
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.hasTasks,
    required this.onTap,
  });

  final String label;
  final int date;
  final bool isSelected;
  final bool isToday;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dateColor =
        isSelected ? Colors.white : (isToday ? kGreen : kTextDark);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? kGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : kTextMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$date',
              style: TextStyle(
                fontSize: 20,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                color: dateColor,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: !hasTasks
                    ? Colors.transparent
                    : (isSelected ? Colors.white : const Color(0xFFA8C8A8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
