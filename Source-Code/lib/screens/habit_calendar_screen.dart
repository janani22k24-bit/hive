import 'package:material_ui/material_ui.dart';

enum DayHabitStatus { completed, missed, upcoming }

class HabitCalendarScreen extends StatefulWidget {
  const HabitCalendarScreen({super.key});

  @override
  State<HabitCalendarScreen> createState() => _HabitCalendarScreenState();
}

class _HabitCalendarScreenState extends State<HabitCalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  DayHabitStatus _statusForDay(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalized = DateTime(day.year, day.month, day.day);

    if (normalized.isAfter(today)) {
      return DayHabitStatus.upcoming;
    }
    // Deterministic sample pattern for past/current days
    if (normalized.day % 5 == 0) {
      return DayHabitStatus.missed;
    }
    return DayHabitStatus.completed;
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final leadingEmpty = (firstDayOfMonth.weekday - 1) % 7;

    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final selectedStatus = _statusForDay(_selectedDay);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            'Habit Calendar',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Track completed, missed, and upcoming habit days',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),

          // Legend
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _LegendItem(color: colors.primary, label: 'Completed'),
              _LegendItem(color: colors.error, label: 'Missed'),
              _LegendItem(color: colors.outlineVariant, label: 'Upcoming'),
            ],
          ),
          const SizedBox(height: 16),

          // Calendar Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                        tooltip: 'Previous month',
                      ),
                      Text(
                        '${monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right),
                        tooltip: 'Next month',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: weekdays
                        .map(
                          (d) => Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: leadingEmpty + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < leadingEmpty) {
                        return const SizedBox.shrink();
                      }
                      final dayNum = index - leadingEmpty + 1;
                      final date = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
                      final status = _statusForDay(date);
                      final isSelected = _selectedDay.year == date.year &&
                          _selectedDay.month == date.month &&
                          _selectedDay.day == date.day;

                      final Color bgColor;
                      final Color fgColor;
                      switch (status) {
                        case DayHabitStatus.completed:
                          bgColor = colors.primaryContainer;
                          fgColor = colors.onPrimaryContainer;
                        case DayHabitStatus.missed:
                          bgColor = colors.errorContainer;
                          fgColor = colors.onErrorContainer;
                        case DayHabitStatus.upcoming:
                          bgColor = colors.surfaceContainerHighest;
                          fgColor = colors.onSurfaceVariant;
                      }

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _selectedDay = date),
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(color: colors.primary, width: 2)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$dayNum',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: fgColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Selected Day Summary
          Card(
            child: ListTile(
              leading: Icon(
                selectedStatus == DayHabitStatus.completed
                    ? Icons.check_circle_rounded
                    : selectedStatus == DayHabitStatus.missed
                        ? Icons.cancel_rounded
                        : Icons.schedule_rounded,
                color: selectedStatus == DayHabitStatus.completed
                    ? colors.primary
                    : selectedStatus == DayHabitStatus.missed
                        ? colors.error
                        : colors.onSurfaceVariant,
              ),
              title: Text(
                '${monthNames[_selectedDay.month - 1]} ${_selectedDay.day}, ${_selectedDay.year}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                selectedStatus == DayHabitStatus.completed
                    ? 'All scheduled habits completed'
                    : selectedStatus == DayHabitStatus.missed
                        ? 'Missed daily habit check-in'
                        : 'Upcoming scheduled habit day',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
