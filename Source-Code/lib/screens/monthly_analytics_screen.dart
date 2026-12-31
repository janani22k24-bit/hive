import 'package:material_ui/material_ui.dart';

class MonthlyAnalyticsScreen extends StatefulWidget {
  const MonthlyAnalyticsScreen({super.key});

  @override
  State<MonthlyAnalyticsScreen> createState() => _MonthlyAnalyticsScreenState();
}

class _MonthlyAnalyticsScreenState extends State<MonthlyAnalyticsScreen> {
  late DateTime _selectedMonth;
  String _chartPeriod = 'Weekly';
  int _selectedBarIndex = 2;

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final weeklyData = [
      (label: 'Wk 1', rate: 0.78, detail: '24 / 31 habits completed'),
      (label: 'Wk 2', rate: 0.85, detail: '26 / 31 habits completed'),
      (label: 'Wk 3', rate: 0.91, detail: '28 / 31 habits completed'),
      (label: 'Wk 4', rate: 0.88, detail: '27 / 31 habits completed'),
    ];
    final monthlyData = [
      (label: 'Sep', rate: 0.72, detail: '89 / 120 habits completed'),
      (label: 'Oct', rate: 0.79, detail: '98 / 124 habits completed'),
      (label: 'Nov', rate: 0.83, detail: '100 / 120 habits completed'),
      (label: 'Dec', rate: 0.85, detail: '105 / 124 habits completed'),
    ];
    final activeData = _chartPeriod == 'Weekly' ? weeklyData : monthlyData;
    final safeIndex = _selectedBarIndex.clamp(0, activeData.length - 1);
    final selectedPoint = activeData[safeIndex];
    final habitReports = [
      (name: 'Check Rainwater Tank Level', completed: 27, total: 31, rate: 0.87),
      (name: 'Clean Gutter & Filter Mesh', completed: 24, total: 31, rate: 0.77),
      (name: 'Log Daily Water Usage', completed: 25, total: 31, rate: 0.81),
      (name: 'Review Weather Forecast', completed: 29, total: 31, rate: 0.94),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Analytics'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // Month Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _changeMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${_monthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => _changeMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Summary KPIs
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Completion Rate',
                            style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '85%',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '105 / 124 check-ins',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Consistency Score',
                            style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'A-',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.tertiary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+6% vs last month',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Interactive Weekly / Monthly Progress Graph
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress Graph',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'Weekly', label: Text('Weekly')),
                            ButtonSegment(value: 'Monthly', label: Text('Monthly')),
                          ],
                          selected: {_chartPeriod},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _chartPeriod = selection.first;
                              _selectedBarIndex = 0;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(activeData.length, (i) {
                          final item = activeData[i];
                          final isSelected = i == safeIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedBarIndex = i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${(item.rate * 100).round()}%',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                        color: isSelected ? colors.primary : colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: AnimatedFractionallySizedBox(
                                          duration: const Duration(milliseconds: 250),
                                          heightFactor: item.rate,
                                          widthFactor: 0.72,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: isSelected ? colors.primary : colors.primaryContainer,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.label,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${selectedPoint.label}: ${(selectedPoint.rate * 100).round()}% • ${selectedPoint.detail}',
                        style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Habit Consistency Report
            Text(
              'Consistency Report',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...habitReports.map((report) {
              final percent = (report.rate * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                report.name,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              '$percent% (${report.completed}/${report.total}d)',
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: report.rate,
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainerHighest,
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
