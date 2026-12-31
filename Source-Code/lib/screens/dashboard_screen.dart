import 'package:material_ui/material_ui.dart';

import 'create_habit_screen.dart';

class _HabitItem {
  _HabitItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.streakDays,
    this.completed = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final int streakDays;
  bool completed;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<_HabitItem> _habits = [
    _HabitItem(
      title: 'Check Rainwater Tank Level',
      subtitle: 'Morning storage inspection',
      icon: Icons.water_drop_outlined,
      streakDays: 7,
      completed: true,
    ),
    _HabitItem(
      title: 'Clean Gutter & Filter Mesh',
      subtitle: 'Keep inflow debris-free',
      icon: Icons.filter_alt_outlined,
      streakDays: 5,
      completed: true,
    ),
    _HabitItem(
      title: 'Log Daily Water Usage',
      subtitle: 'Track garden & household use',
      icon: Icons.edit_note_rounded,
      streakDays: 4,
      completed: false,
    ),
    _HabitItem(
      title: 'Review Weather Forecast',
      subtitle: 'Plan catchment capacity',
      icon: Icons.cloud_outlined,
      streakDays: 6,
      completed: false,
    ),
  ];

  int get _completedCount => _habits.where((h) => h.completed).length;
  double get _progress => _habits.isEmpty ? 0 : _completedCount / _habits.length;
  int get _currentStreak => 7;

  Future<void> _openCreateHabit() async {
    final result = await Navigator.of(context).push<NewHabitData>(
      MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
    );
    if (result != null && mounted) {
      setState(() {
        _habits.insert(
          0,
          _HabitItem(
            title: result.name,
            subtitle: '${result.category} • Goal: ${result.dailyGoal}',
            icon: result.icon,
            streakDays: 0,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progressPercent = (_progress * 100).round();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hive Dashboard',
                    style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Daily habits & conservation progress',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded, color: colors.primary, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      '$_currentStreak d',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Progress & Stats Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily Progress',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$progressPercent%',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 10,
                      backgroundColor: colors.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.check_circle_outline,
                          label: 'Completed Tasks',
                          value: '$_completedCount / ${_habits.length}',
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.local_fire_department_outlined,
                          label: 'Best Streak',
                          value: '$_currentStreak Days',
                          color: colors.tertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Daily Habits Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Habits',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              FilledButton.tonalIcon(
                onPressed: _openCreateHabit,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Habit'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._habits.map((habit) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: CheckboxListTile(
                  value: habit.completed,
                  onChanged: (val) => setState(() => habit.completed = val ?? false),
                  secondary: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: habit.completed ? colors.primaryContainer : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      habit.icon,
                      color: habit.completed ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    habit.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: habit.completed ? TextDecoration.lineThrough : null,
                      color: habit.completed ? colors.onSurfaceVariant : colors.onSurface,
                    ),
                  ),
                  subtitle: Text('${habit.subtitle} • ${habit.streakDays}d streak'),
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
              ),
            );
          }),
          const SizedBox(height: 14),

          // Rainwater Calculator Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('READY TO PLAN?', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text(
                  'Estimate your rainwater potential',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: widget.onCalculate,
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  icon: const Icon(Icons.calculate),
                  label: const Text('Start calculation'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
