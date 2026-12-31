import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class _HiveMember {
  const _HiveMember({
    required this.name,
    required this.initials,
    required this.avatarColor,
    required this.progress,
    required this.streakDays,
  });

  final String name;
  final String initials;
  final Color avatarColor;
  final double progress;
  final int streakDays;
}

class _HiveGroup {
  _HiveGroup({
    required this.name,
    required this.description,
    required this.inviteCode,
    required this.memberCount,
  });

  final String name;
  final String description;
  final String inviteCode;
  final int memberCount;
}

class HiveGroupsScreen extends StatefulWidget {
  const HiveGroupsScreen({super.key});

  @override
  State<HiveGroupsScreen> createState() => _HiveGroupsScreenState();
}

class _HiveGroupsScreenState extends State<HiveGroupsScreen> {
  final _random = math.Random();
  String _selectedTab = 'Hives';
  final List<_HiveGroup> _groups = [
    _HiveGroup(
      name: 'Morning Water Savers',
      description: 'Daily tank checks & conservation habits',
      inviteCode: 'HIVE-4829',
      memberCount: 6,
    ),
    _HiveGroup(
      name: 'Eco Roof Collective',
      description: 'Weekly gutter maintenance & rainfall tracking',
      inviteCode: 'HIVE-7315',
      memberCount: 4,
    ),
  ];

  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final suffix = List.generate(5, (_) => chars[_random.nextInt(chars.length)]).join();
    return 'HIVE-$suffix';
  }

  Future<void> _showCreateGroupDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Accountability Hive'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Hive Name',
                    hintText: 'e.g., Weekend Gardeners',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a Hive name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Goal / Description',
                    hintText: 'e.g., Daily rainwater check-in',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (created == true && mounted) {
      final code = _generateInviteCode();
      setState(() {
        _groups.insert(
          0,
          _HiveGroup(
            name: nameController.text.trim(),
            description: descController.text.trim(),
            inviteCode: code,
            memberCount: 1,
          ),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hive created! Invite code: $code')),
      );
    }

    nameController.dispose();
    descController.dispose();
  }

  Future<void> _showJoinGroupDialog() async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();

    final joined = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Join Hive'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Invitation Code',
                hintText: 'e.g., HIVE-9421',
                prefixIcon: Icon(Icons.vpn_key_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final code = value?.trim().toUpperCase() ?? '';
                if (code.isEmpty) {
                  return 'Please enter an invitation code';
                }
                if (!code.startsWith('HIVE-') || code.length < 7) {
                  return 'Enter a valid code (e.g., HIVE-9421)';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Join'),
            ),
          ],
        );
      },
    );

    if (joined == true && mounted) {
      final code = codeController.text.trim().toUpperCase();
      final alreadyJoined = _groups.any((g) => g.inviteCode.toUpperCase() == code);
      if (alreadyJoined) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You are already a member of $code')),
        );
      } else {
        setState(() {
          _groups.insert(
            0,
            _HiveGroup(
              name: 'Community Hive ($code)',
              description: 'Joined via invitation code',
              inviteCode: code,
              memberCount: 5,
            ),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Joined Hive $code!')),
        );
      }
    }

    codeController.dispose();
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Copied invite code $code')),
      );
  }

  void _showMembersSheet(_HiveGroup group) {
    final members = <_HiveMember>[
      const _HiveMember(
        name: 'You (Host)',
        initials: 'YO',
        avatarColor: Color(0xFF177B86),
        progress: 0.90,
        streakDays: 7,
      ),
      const _HiveMember(
        name: 'Aarav Patel',
        initials: 'AP',
        avatarColor: Color(0xFF2E7D32),
        progress: 0.82,
        streakDays: 6,
      ),
      const _HiveMember(
        name: 'Maya Lin',
        initials: 'ML',
        avatarColor: Color(0xFF6A1B9A),
        progress: 0.75,
        streakDays: 5,
      ),
      const _HiveMember(
        name: 'Liam Carter',
        initials: 'LC',
        avatarColor: Color(0xFFD84315),
        progress: 0.60,
        streakDays: 3,
      ),
    ];

    members.sort((a, b) {
      final byProgress = b.progress.compareTo(a.progress);
      return byProgress != 0 ? byProgress : b.streakDays.compareTo(a.streakDays);
    });

    final sharedProgress = members.isEmpty
        ? 0.0
        : members.map((m) => m.progress).reduce((a, b) => a + b) / members.length;
    final sharedPercent = (sharedProgress * 100).round();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${group.name} Members',
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${members.length} active members • Code: ${group.inviteCode}',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Shared Hive Consistency',
                            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$sharedPercent%',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: sharedProgress,
                          minHeight: 8,
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(members.length, (index) {
                  final member = members[index];
                  final percent = (member.progress * 100).round();
                  final rank = index + 1;
                  final tier = percent >= 85
                      ? 'Top Consistent'
                      : percent >= 70
                          ? 'Steady'
                          : 'Building';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '#$rank',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: rank == 1 ? colors.primary : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: member.avatarColor,
                          child: Text(
                            member.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${member.name} • $tier',
                                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '$percent% • ${member.streakDays}d',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: member.progress,
                                  minHeight: 7,
                                  backgroundColor: colors.surfaceContainerHighest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hive Groups',
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accountability groups with unique invite codes',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _showJoinGroupDialog,
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Join'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _showCreateGroupDialog,
                icon: const Icon(Icons.group_add_outlined, size: 18),
                label: const Text('Create'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Hives', icon: Icon(Icons.hive_outlined), label: Text('Hives')),
              ButtonSegment(value: 'Leaderboard', icon: Icon(Icons.leaderboard_outlined), label: Text('Ranks')),
              ButtonSegment(value: 'Activity', icon: Icon(Icons.timeline_outlined), label: Text('Activity')),
            ],
            selected: {_selectedTab},
            onSelectionChanged: (selection) => setState(() => _selectedTab = selection.first),
          ),
          const SizedBox(height: 16),
          if (_selectedTab == 'Leaderboard')
            ..._buildLeaderboard(colors, textTheme)
          else if (_selectedTab == 'Activity')
            ..._buildActivityFeed(colors, textTheme)
          else
            ..._groups.map((group) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _showMembersSheet(group),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.hive_outlined, color: colors.onPrimaryContainer),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.name,
                                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  group.description,
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text('${group.memberCount} members'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.vpn_key_outlined, size: 16, color: colors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  group.inviteCode,
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: () => _copyCode(group.inviteCode),
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Copy'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _showMembersSheet(group),
                          icon: const Icon(Icons.people_outline, size: 16),
                          label: const Text('View Members'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          }),
        ],
      ),
    );
  }

  List<Widget> _buildLeaderboard(ColorScheme colors, TextTheme textTheme) {
    final rankedMembers = <_HiveMember>[
      const _HiveMember(
        name: 'You (Host)',
        initials: 'YO',
        avatarColor: Color(0xFF177B86),
        progress: 0.92,
        streakDays: 9,
      ),
      const _HiveMember(
        name: 'Aarav Patel',
        initials: 'AP',
        avatarColor: Color(0xFF2E7D32),
        progress: 0.86,
        streakDays: 7,
      ),
      const _HiveMember(
        name: 'Maya Lin',
        initials: 'ML',
        avatarColor: Color(0xFF6A1B9A),
        progress: 0.78,
        streakDays: 6,
      ),
      const _HiveMember(
        name: 'Sofia Gomez',
        initials: 'SG',
        avatarColor: Color(0xFF00838F),
        progress: 0.72,
        streakDays: 5,
      ),
      const _HiveMember(
        name: 'Liam Carter',
        initials: 'LC',
        avatarColor: Color(0xFFD84315),
        progress: 0.64,
        streakDays: 3,
      ),
    ]..sort((a, b) {
        final byProgress = b.progress.compareTo(a.progress);
        return byProgress != 0 ? byProgress : b.streakDays.compareTo(a.streakDays);
      });

    return List.generate(rankedMembers.length, (index) {
      final member = rankedMembers[index];
      final rank = index + 1;
      final percent = (member.progress * 100).round();
      final Color? medalColor = rank == 1
          ? const Color(0xFFFFB300)
          : rank == 2
              ? const Color(0xFF90A4AE)
              : rank == 3
                  ? const Color(0xFFBF6E3C)
                  : null;

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 28,
                  child: medalColor != null
                      ? Icon(Icons.emoji_events_rounded, color: medalColor, size: 22)
                      : Text(
                          '#$rank',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  backgroundColor: member.avatarColor,
                  child: Text(
                    member.initials,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            title: Text(
              member.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${member.streakDays} day streak'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '$percent%',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _buildActivityFeed(ColorScheme colors, TextTheme textTheme) {
    final activities = [
      (
        name: 'Aarav Patel',
        initials: 'AP',
        color: const Color(0xFF2E7D32),
        action: 'completed "Check Rainwater Tank Level"',
        hive: 'Morning Water Savers',
        time: '12m ago',
        icon: Icons.check_circle_outline,
      ),
      (
        name: 'Maya Lin',
        initials: 'ML',
        color: const Color(0xFF6A1B9A),
        action: 'reached a 6-day conservation streak',
        hive: 'Eco Roof Collective',
        time: '45m ago',
        icon: Icons.local_fire_department_outlined,
      ),
      (
        name: 'Sofia Gomez',
        initials: 'SG',
        color: const Color(0xFF00838F),
        action: 'logged 18 L of harvested water usage',
        hive: 'Morning Water Savers',
        time: '2h ago',
        icon: Icons.water_drop_outlined,
      ),
      (
        name: 'Liam Carter',
        initials: 'LC',
        color: const Color(0xFFD84315),
        action: 'joined Eco Roof Collective',
        hive: 'Eco Roof Collective',
        time: '5h ago',
        icon: Icons.group_add_outlined,
      ),
    ];

    return activities.map((item) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: item.color,
              child: Text(
                item.initials,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
            title: RichText(
              text: TextSpan(
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
                children: [
                  TextSpan(text: item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: ' ${item.action}'),
                ],
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${item.hive} • ${item.time}'),
            ),
            trailing: Icon(item.icon, color: colors.primary, size: 20),
          ),
        ),
      );
    }).toList();
  }
}
