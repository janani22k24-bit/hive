import 'package:material_ui/material_ui.dart';

enum NudgeType { reminder, achievement, groupUpdate }

class _NudgeItem {
  _NudgeItem({
    required this.type,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isRead = false,
  });

  final NudgeType type;
  final String title;
  final String message;
  final String timeAgo;
  bool isRead;
}

class NudgesScreen extends StatefulWidget {
  const NudgesScreen({super.key});

  @override
  State<NudgesScreen> createState() => _NudgesScreenState();
}

class _NudgesScreenState extends State<NudgesScreen> {
  String _selectedFilter = 'All';

  final List<_NudgeItem> _nudges = [
    _NudgeItem(
      type: NudgeType.achievement,
      title: '7-Day Streak Unlocked!',
      message: 'You checked your rainwater tank 7 days in a row. Keep it up!',
      timeAgo: '10m ago',
    ),
    _NudgeItem(
      type: NudgeType.groupUpdate,
      title: 'Morning Water Savers',
      message: 'Aarav Patel just completed all daily habits for today.',
      timeAgo: '35m ago',
    ),
    _NudgeItem(
      type: NudgeType.reminder,
      title: 'Habit Reminder',
      message: 'Don\'t forget to log your daily water usage before evening.',
      timeAgo: '2h ago',
    ),
    _NudgeItem(
      type: NudgeType.groupUpdate,
      title: 'Eco Roof Collective',
      message: 'Maya Lin shared a new weekly gutter maintenance tip.',
      timeAgo: 'Yesterday',
      isRead: true,
    ),
  ];

  List<_NudgeItem> get _filteredNudges {
    if (_selectedFilter == 'Reminders') {
      return _nudges.where((n) => n.type == NudgeType.reminder).toList();
    }
    if (_selectedFilter == 'Achievements') {
      return _nudges.where((n) => n.type == NudgeType.achievement).toList();
    }
    if (_selectedFilter == 'Group Updates') {
      return _nudges.where((n) => n.type == NudgeType.groupUpdate).toList();
    }
    return _nudges;
  }

  void _markAllRead() {
    setState(() {
      for (final n in _nudges) {
        n.isRead = true;
      }
    });
  }

  void _sendFriendlyNudge() {
    setState(() {
      _nudges.insert(
        0,
        _NudgeItem(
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

    final filtered = _filteredNudges;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sendFriendlyNudge,
        icon: const Icon(Icons.notifications_active_outlined),
        label: const Text('Send Nudge'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: ['All', 'Reminders', 'Achievements', 'Group Updates'].map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final nudge = filtered[index];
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
                onTap: () => setState(() => nudge.isRead = true),
                trailing: nudge.isRead
                    ? null
                    : Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
          ],
        ),
      ),
    );
  }
}
