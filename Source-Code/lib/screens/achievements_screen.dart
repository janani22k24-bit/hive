import 'package:material_ui/material_ui.dart';

class _AchievementBadge {
  const _AchievementBadge({
    required this.title,
    required this.description,
    required this.targetDays,
    required this.icon,
  });

  final String title;
  final String description;
  final int targetDays;
  final IconData icon;
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  final int currentStreak;
  final int longestStreak;

  static const _badges = [
    _AchievementBadge(
      title: 'First Drop',
      description: 'Complete your first 1-day habit streak',
      targetDays: 1,
      icon: Icons.water_drop_rounded,
    ),
    _AchievementBadge(
      title: 'Steady Flow',
      description: 'Maintain a 3-day habit streak',
      targetDays: 3,
      icon: Icons.waves_rounded,
    ),
    _AchievementBadge(
      title: 'Week Warrior',
      description: 'Reach a 7-day habit streak milestone',
      targetDays: 7,
      icon: Icons.local_fire_department_rounded,
    ),
    _AchievementBadge(
      title: 'Two-Week Tide',
      description: 'Reach a 14-day habit streak milestone',
      targetDays: 14,
      icon: Icons.bolt_rounded,
    ),
    _AchievementBadge(
      title: 'Monthly Monsoon',
      description: 'Reach a 30-day habit streak milestone',
      targetDays: 30,
      icon: Icons.workspace_premium_rounded,
    ),
    _AchievementBadge(
      title: 'Hive Legend',
      description: 'Reach a 60-day habit streak milestone',
      targetDays: 60,
      icon: Icons.emoji_events_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final best = longestStreak > currentStreak ? longestStreak : currentStreak;
    final unlockedCount = _badges.where((b) => best >= b.targetDays).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 42),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$unlockedCount / ${_badges.length} Milestones Unlocked',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Best Streak: $best Days',
                          style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._badges.map((badge) {
              final unlocked = best >= badge.targetDays;
              final progress = (best / badge.targetDays).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: unlocked ? colors.primaryContainer : colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            badge.icon,
                            color: unlocked ? colors.primary : colors.onSurfaceVariant,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    badge.title,
                                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: unlocked ? colors.primaryContainer : colors.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      unlocked ? 'Unlocked' : '$best/${badge.targetDays}d',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: unlocked ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                badge.description,
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              if (!unlocked) ...[
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 6,
                                    backgroundColor: colors.surfaceContainerHighest,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
