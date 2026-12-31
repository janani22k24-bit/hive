import 'package:material_ui/material_ui.dart';

import '../services/cloud_sync_service.dart';
import 'achievements_screen.dart';
import 'create_habit_screen.dart';
import 'monthly_analytics_screen.dart';
import 'nudges_screen.dart';
import 'profile_screen.dart';

class _HabitItem {
  _HabitItem({
    required this.title,
    required this.category,
    required this.dailyGoal,
    required this.icon,
    required this.streakDays,
    int? bestStreakDays,
    this.completed = false,
  }) : bestStreakDays = bestStreakDays ?? streakDays;

  String title;
  String category;
  String dailyGoal;
  IconData icon;
  int streakDays;
  int bestStreakDays;
  bool completed;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onOpenSettings,
  });

  final VoidCallback onCalculate;
  final VoidCallback? onOpenSettings;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<_HabitItem> _habits = [
    _HabitItem(
      title: 'Check Rainwater Tank Level',
      category: 'Water',
      dailyGoal: 'Morning inspection',
      icon: Icons.water_drop_outlined,
      streakDays: 7,
      completed: true,
    ),
    _HabitItem(
      title: 'Clean Gutter & Filter Mesh',
      category: 'Maintenance',
      dailyGoal: 'Keep inflow clear',
      icon: Icons.filter_alt_outlined,
      streakDays: 5,
      completed: true,
    ),
    _HabitItem(
      title: 'Log Daily Water Usage',
      category: 'Water',
      dailyGoal: 'Record daily liters',
      icon: Icons.edit_note_rounded,
      streakDays: 4,
      completed: false,
    ),
    _HabitItem(
      title: 'Review Weather Forecast',
      category: 'Planning',
      dailyGoal: 'Check rainfall alert',
      icon: Icons.cloud_outlined,
      streakDays: 6,
      completed: false,
    ),
  ];

  int get _completedCount => _habits.where((h) => h.completed).length;
  double get _progress => _habits.isEmpty ? 0 : _completedCount / _habits.length;

  int get _currentStreak {
    final completed = _habits.where((h) => h.completed).toList();
    if (completed.isEmpty) return 0;
    return completed.map((h) => h.streakDays).reduce((a, b) => a > b ? a : b);
  }

  int get _longestStreak {
    if (_habits.isEmpty) return 0;
    final maxBest = _habits.map((h) => h.bestStreakDays).reduce((a, b) => a > b ? a : b);
    return _currentStreak > maxBest ? _currentStreak : maxBest;
  }

  String _filter = 'All';
  bool _suggestionDismissed = false;

  _HabitItem? get _mostMissedHabit {
    final pending = _habits.where((h) => !h.completed).toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => a.streakDays.compareTo(b.streakDays));
    return pending.first;
  }

  List<int> get _filteredIndices {
    final indices = <int>[];
    for (var i = 0; i < _habits.length; i++) {
      if (_filter == 'All' ||
          (_filter == 'Completed' && _habits[i].completed) ||
          (_filter == 'Pending' && !_habits[i].completed)) {
        indices.add(i);
      }
    }
    return indices;
  }

  Future<void> _triggerCloudSync() async {
    final payload = _habits
        .map(
          (h) => {
            'title': h.title,
            'category': h.category,
            'dailyGoal': h.dailyGoal,
            'completed': h.completed,
            'streakDays': h.streakDays,
          },
        )
        .toList();
    await CloudSyncService.instance.syncHabits(payload);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Cloud data synchronized'),
        ),
      );
  }

  void _toggleHabitStatus(int index, bool completed) {
    setState(() {
      final habit = _habits[index];
      if (habit.completed == completed) return;
      habit.completed = completed;
      if (completed) {
        habit.streakDays += 1;
        if (habit.streakDays > habit.bestStreakDays) {
          habit.bestStreakDays = habit.streakDays;
        }
      } else if (habit.streakDays > 0) {
        habit.streakDays -= 1;
      }
    });
    final habit = _habits[index];
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            completed
                ? '"${habit.title}" marked as Completed'
                : '"${habit.title}" marked as Pending',
          ),
        ),
      );
  }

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
            category: result.category,
            dailyGoal: result.dailyGoal,
            icon: result.icon,
            streakDays: 0,
          ),
        );
      });
    }
  }

  Future<void> _editHabit(int index) async {
    final habit = _habits[index];
    final result = await Navigator.of(context).push<NewHabitData>(
      MaterialPageRoute(
        builder: (_) => CreateHabitScreen(
          initialName: habit.title,
          initialCategory: habit.category,
          initialGoal: habit.dailyGoal,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        habit.title = result.name;
        habit.category = result.category;
        habit.dailyGoal = result.dailyGoal;
        habit.icon = result.icon;
      });
    }
  }

  void _deleteHabit(int index) {
    final removed = _habits[index];
    setState(() => _habits.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (mounted) {
              setState(() => _habits.insert(index.clamp(0, _habits.length), removed));
            }
          },
        ),
      ),
    );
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(
                            totalHabits: _habits.length,
                            completedToday: _completedCount,
                            currentStreak: _currentStreak,
                            longestStreak: _longestStreak,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_outline),
                    tooltip: 'Profile',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AchievementsScreen(
                            currentStreak: _currentStreak,
                            longestStreak: _longestStreak,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.emoji_events_outlined),
                    tooltip: 'Achievements',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MonthlyAnalyticsScreen()),
                      );
                    },
                    icon: const Icon(Icons.bar_chart_rounded),
                    tooltip: 'Monthly Analytics',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NudgesScreen()),
                      );
                    },
                    icon: const Icon(Icons.notifications_outlined),
                    tooltip: 'Gentle Nudges',
                  ),
                  if (widget.onOpenSettings != null)
                    IconButton(
                      onPressed: widget.onOpenSettings,
                      icon: const Icon(Icons.settings_outlined),
                      tooltip: 'Settings',
                    ),
                  StreamBuilder<SyncStatus>(
                    stream: CloudSyncService.instance.syncStatusStream,
                    initialData: CloudSyncService.instance.currentStatus,
                    builder: (context, snapshot) {
                      final status = snapshot.data ?? SyncStatus.synced;
                      final icon = status == SyncStatus.syncing
                          ? Icons.sync_rounded
                          : status == SyncStatus.offline
                              ? Icons.cloud_off_outlined
                              : Icons.cloud_done_outlined;
                      return IconButton(
                        onPressed: _triggerCloudSync,
                        icon: Icon(icon, size: 20),
                        tooltip: status == SyncStatus.syncing
                            ? 'Syncing...'
                            : status == SyncStatus.offline
                                ? 'Offline'
                                : 'Cloud Synced (tap to sync)',
                      );
                    },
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
                          label: 'Current Streak',
                          value: '$_currentStreak Days',
                          color: colors.tertiary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.emoji_events_outlined,
                          label: 'Longest Streak',
                          value: '$_longestStreak Days',
                          color: colors.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Smart Suggestions Card
          if (!_suggestionDismissed && _mostMissedHabit != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_outline_rounded, color: colors.onSecondaryContainer),
                          const SizedBox(width: 8),
                          Text(
                            'Smart Suggestion',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => setState(() => _suggestionDismissed = true),
                            icon: Icon(Icons.close, size: 18, color: colors.onSecondaryContainer),
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Dismiss',
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '"${_mostMissedHabit!.title}" is frequently missed. Try pairing it right after a completed morning habit or setting a smaller daily goal.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonal(
                          onPressed: () {
                            final targetIndex = _habits.indexOf(_mostMissedHabit!);
                            if (targetIndex != -1) {
                              _editHabit(targetIndex);
                            }
                          },
                          child: const Text('Adjust Goal'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Daily Habits Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Check-In',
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
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'All', label: Text('All')),
              ButtonSegment(value: 'Pending', label: Text('Pending')),
              ButtonSegment(value: 'Completed', label: Text('Completed')),
            ],
            selected: {_filter},
            onSelectionChanged: (selection) => setState(() => _filter = selection.first),
          ),
          const SizedBox(height: 12),
          ..._filteredIndices.map((index) {
            final habit = _habits[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  onTap: () => _toggleHabitStatus(index, !habit.completed),
                  leading: Checkbox(
                    value: habit.completed,
                    onChanged: (val) => _toggleHabitStatus(index, val ?? false),
                  ),
                  title: Text(
                    habit.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: habit.completed ? TextDecoration.lineThrough : null,
                      color: habit.completed ? colors.onSurfaceVariant : colors.onSurface,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: habit.completed ? colors.primaryContainer : colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            habit.completed ? 'Completed' : 'Pending',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: habit.completed ? colors.onPrimaryContainer : colors.onSecondaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${habit.category} • ${habit.dailyGoal}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editHabit(index);
                      } else if (value == 'delete') {
                        _deleteHabit(index);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18),
                            SizedBox(width: 8),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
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
