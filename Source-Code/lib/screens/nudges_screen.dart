import 'package:material_ui/material_ui.dart';

enum NudgeType { reminder, achievement, groupUpdate }

class _NudgeItem {
  const _NudgeItem({
    required this.type,
    required this.title,
    required this.message,
    required this.timeAgo,
  });

  final NudgeType type;
  final String title;
  final String message;
  final String timeAgo;
}

class NudgesScreen extends StatefulWidget {
  const NudgesScreen({super.key});

  @override
  State<NudgesScreen> createState() => _NudgesScreenState();
}

class _NudgesScreenState extends State<NudgesScreen> {
  final List<_NudgeItem> _nudges = [
    const _NudgeItem(
      type: NudgeType.achievement,
      title: '7-Day Streak Unlocked!',
      message: 'You checked your rainwater tank 7 days in a row. Keep it up!',
      timeAgo: '10m ago',
    ),
    const _NudgeItem(
      type: NudgeType.groupUpdate,
      title: 'Morning Water Savers',
      message: 'Aarav Patel just completed all daily habits for today.',
      timeAgo: '35m ago',
    ),
    const _NudgeItem(
      type: NudgeType.reminder,
      title: 'Friendly Reminder',
      message: 'Don\'t forget to log your daily water usage before evening.',
      timeAgo: '2h ago',
    ),
    const _NudgeItem(
      type: NudgeType.groupUpdate,
      title: 'Eco Roof Collective',
      message: 'Maya Lin shared a new weekly gutter maintenance tip.',
      timeAgo: 'Yesterday',
    ),
  ];

  void _sendFriendlyNudge() {
    setState(() {
      _nudges.insert(
        0,
        const _NudgeItem(
          type: NudgeType.reminder,
          title: 'Nudge Sent to Hive',
          message: 'You sent a friendly encouragement to Morning Water Savers!',
          timeAgo: 'Just now',
        ),
      );
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Friendly nudge sent to your Hive!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gentle Nudges'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sendFriendlyNudge,
        icon: const Icon(Icons.notifications_active_outlined),
        label: const Text('Send Nudge'),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
          itemCount: _nudges.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final nudge = _nudges[index];
            final IconData icon;
            final Color bgColor;
            final Color fgColor;

            switch (nudge.type) {
              case NudgeType.reminder:
                icon = Icons.notifications_none_rounded;
                bgColor = colors.primaryContainer;
                fgColor = colors.onPrimaryContainer;
              case NudgeType.achievement:
                icon = Icons.emoji_events_outlined;
                bgColor = colors.tertiaryContainer;
                fgColor = colors.onTertiaryContainer;
              case NudgeType.groupUpdate:
                icon = Icons.groups_outlined;
                bgColor = colors.secondaryContainer;
                fgColor = colors.onSecondaryContainer;
            }

            return Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fgColor),
                ),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        nudge.title,
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      nudge.timeAgo,
                      style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(nudge.message),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
