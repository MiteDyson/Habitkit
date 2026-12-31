import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chart_painter.dart';
import '../../widgets/themed_card.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String? _selectedHabitId;
  int _year = DateTime.now().year;

  int _computeCompletionRate(HabitProvider provider, int year, String? habitId) {
    final ratioMap = provider.getYearCompletionRatioMap(year, habitId: habitId);
    if (ratioMap.isEmpty) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    double sum = 0;
    int counted = 0;
    for (final entry in ratioMap.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 3) continue;
      final d = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      if (d.isAfter(today)) continue;
      counted++;
      sum += entry.value;
    }
    if (counted == 0) return 0;
    return ((sum / counted) * 100).round().clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habits = provider.habits;
    final completions = provider.getTotalCompletions(habitId: _selectedHabitId);
    final completionRate =
        _computeCompletionRate(provider, _year, _selectedHabitId);
    final currentStreak =
        provider.getCurrentStreak(habitId: _selectedHabitId);
    final bestStreak = provider.getBestStreak(habitId: _selectedHabitId);
    final monthlyData =
        provider.getMonthlyData(_year, habitId: _selectedHabitId);

    final selectedHabit = _selectedHabitId != null
        ? habits.where((h) => h.id == _selectedHabitId).isNotEmpty
            ? habits.firstWhere((h) => h.id == _selectedHabitId)
            : null
        : null;

    final activeColor = selectedHabit != null
        ? (isDark
            ? TailwindColors.getBaseColor(selectedHabit.colorName, isDark: true)
            : selectedHabit.color)
        : (isDark ? const Color(0xFF9B98FF) : AppTheme.purple);
    final activeColorBg = activeColor.withValues(alpha: 0.14);

    final cardColor = isDark ? const Color(0xFF141416) : Colors.white;
    final cardBorder = isDark
        ? Border.all(color: Colors.white.withValues(alpha: 0.07))
        : null;

    final bgDecoration = isDark
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(const Color(0xFF0d0d0f), activeColor, context.read<HabitProvider>().tint(0.14))!,
                const Color(0xFF0d0d0f),
              ],
              stops: const [0.0, 0.35],
            ),
          )
        : BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0d0d0f) : null,
      body: Container(
        decoration: bgDecoration,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: circular habit icon switcher + Done pill
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: habits.length + 1,
                          itemBuilder: (ctx, index) {
                            if (index == 0) {
                              final isActive = _selectedHabitId == null;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedHabitId = null),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF1c1c1f)
                                          : const Color(0xFFF0F0F0),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isActive
                                            ? activeColor
                                            : (isDark
                                                ? Colors.white.withValues(alpha: 0.08)
                                                : const Color(0xFFE0E0E0)),
                                        width: isActive ? 1.8 : 1.0,
                                      ),
                                    ),
                                    child: Icon(
                                      LucideIcons.layoutGrid300,
                                      size: 17,
                                      color: isActive
                                          ? activeColor
                                          : (isDark
                                              ? const Color(0xFFa0a0a6)
                                              : const Color(0xFF666666)),
                                    ),
                                  ),
                                ),
                              );
                            }

                            final habit = habits[index - 1];
                            final isActive = _selectedHabitId == habit.id;
                            final hColor = isDark
                                ? TailwindColors.getBaseColor(
                                    habit.colorName,
                                    isDark: true,
                                  )
                                : habit.color;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _selectedHabitId = habit.id,
                                ),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1c1c1f)
                                        : const Color(0xFFF0F0F0),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isActive
                                          ? hColor
                                          : (isDark
                                              ? Colors.white.withValues(alpha: 0.08)
                                              : const Color(0xFFE0E0E0)),
                                      width: isActive ? 1.8 : 1.0,
                                    ),
                                  ),
                                  child: Icon(
                                    habit.iconData,
                                    size: 17,
                                    color: isActive
                                        ? hColor
                                        : (isDark
                                            ? const Color(0xFFc7c7cc)
                                            : const Color(0xFF666666)),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF9B98FF)
                              : AppTheme.purple,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Stats content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                  child: Column(
                    children: [
                      // Habit summary card
                      ThemedCard(
                        padding: const EdgeInsets.all(12),
                        color: cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: cardBorder,
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: activeColorBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                selectedHabit?.iconData ??
                                    LucideIcons.layoutGrid300,
                                size: 21,
                                color: activeColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedHabit?.name ?? 'All Habits',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    selectedHabit != null
                                        ? (selectedHabit.description.isNotEmpty
                                            ? selectedHabit.description
                                            : 'Habit statistics')
                                        : '${habits.length} active ${habits.length == 1 ? 'habit' : 'habits'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isDark
                                          ? const Color(0xFF8e8e93)
                                          : const Color(0xFF666666),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Year nav card
                      ThemedCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: cardBorder,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _year--),
                              child: Icon(
                                LucideIcons.chevronLeft300,
                                size: 19,
                                color: isDark
                                    ? const Color(0xFFe5e5ea)
                                    : const Color(0xFF666666),
                              ),
                            ),
                            Text(
                              '$_year',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _year++),
                              child: Icon(
                                LucideIcons.chevronRight300,
                                size: 19,
                                color: isDark
                                    ? const Color(0xFFe5e5ea)
                                    : const Color(0xFF666666),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Year heatmap grid
                      _YearHeatmapGrid(
                        year: _year,
                        habitId: _selectedHabitId,
                        colorName:
                            provider.getHabitColorName(habitId: _selectedHabitId),
                      ),
                      const SizedBox(height: 10),

                      // Top stats row: Completions & Completion Rate
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              icon: LucideIcons.hash300,
                              iconBg: activeColorBg,
                              iconColor: activeColor,
                              value: '$completions',
                              label: 'Completions',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statCard(
                              context,
                              icon: LucideIcons.percent300,
                              iconBg: activeColorBg,
                              iconColor: activeColor,
                              value: '$completionRate',
                              label: 'Completion Rate',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Completions/Month chart
                      ThemedCard(
                        padding: const EdgeInsets.all(15),
                        color: cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: cardBorder,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Completions / Month',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: activeColorBg,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    LucideIcons.lineChart300,
                                    size: 18,
                                    color: activeColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 92,
                              child: CustomPaint(
                                size: const Size(double.infinity, 92),
                                painter: ChartPainter(
                                  data: monthlyData,
                                  lineColor: activeColor,
                                  fillColor: activeColor,
                                  strokeWidth: 2,
                                  showDots: true,
                                  showDottedGrid: isDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                'J', 'F', 'M', 'A', 'M', 'J',
                                'J', 'A', 'S', 'O', 'N', 'D'
                              ]
                                  .map(
                                    (m) => Text(
                                      m,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: Color(0xFF7a7a80),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Streak cards
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              icon: LucideIcons.flame300,
                              iconBg: activeColorBg,
                              iconColor: activeColor,
                              value: '$currentStreak',
                              label: 'Current Streak',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statCard(
                              context,
                              icon: LucideIcons.flame300,
                              iconBg: activeColorBg,
                              iconColor: activeColor,
                              value: '$bestStreak',
                              label: 'Best Streak',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ThemedCard(
      padding: const EdgeInsets.all(15),
      color: isDark ? const Color(0xFF141416) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: isDark
          ? Border.all(color: Colors.white.withValues(alpha: 0.07))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark
                  ? const Color(0xFF8e8e93)
                  : const Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
}

/// Year heatmap grid — shows all days of the year in weekly columns
/// with month labels, matching the reference screenshots.
class _YearHeatmapGrid extends StatelessWidget {
  final int year;
  final String? habitId;
  final String colorName;

  const _YearHeatmapGrid({
    required this.year,
    this.habitId,
    required this.colorName,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ratioMap = provider.getYearCompletionRatioMap(year, habitId: habitId);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31);
    final adjustedStart =
        startDate.subtract(Duration(days: startDate.weekday - 1));

    final List<List<DateTime?>> weeks = [];
    var current = adjustedStart;
    while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
      final List<DateTime?> week = [];
      for (int d = 0; d < 7; d++) {
        final day = current.add(Duration(days: d));
        week.add(day.year == year ? day : null);
      }
      weeks.add(week);
      current = current.add(const Duration(days: 7));
    }

    const monthLabels = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final Map<int, String> weekMonthLabels = {};
    for (int m = 1; m <= 12; m++) {
      for (int w = 0; w < weeks.length; w++) {
        if (weeks[w].any((d) => d != null && d.month == m && d.day <= 7)) {
          weekMonthLabels[w] = monthLabels[m - 1];
          break;
        }
      }
    }

    return ThemedCard(
      padding: const EdgeInsets.all(14),
      color: isDark ? const Color(0xFF141416) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: isDark
          ? Border.all(color: Colors.white.withValues(alpha: 0.07))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 16,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellWidth = constraints.maxWidth / weeks.length;
                return Stack(
                  children: weekMonthLabels.entries.map((e) {
                    return Positioned(
                      left: e.key * cellWidth,
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark
                              ? const Color(0xFF7a7a80)
                              : const Color(0xFF999999),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final totalWidth = constraints.maxWidth;
              const spacing = 1.5;
              final cellSize =
                  (totalWidth - (weeks.length - 1) * spacing) / weeks.length;
              final clampedSize = cellSize.clamp(3.0, 10.0);

              return SizedBox(
                height: clampedSize * 7 + spacing * 6,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: weeks.map((week) {
                    return Expanded(
                      child: Column(
                        children: List.generate(7, (dayIndex) {
                          final date = week[dayIndex];
                          if (date == null) {
                            return SizedBox(
                              height: clampedSize + (dayIndex < 6 ? spacing : 0),
                            );
                          }

                          final key =
                              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          final ratio = ratioMap[key] ?? 0.0;
                          final isFuture = date.isAfter(today);
                          final isToday = date.year == today.year &&
                              date.month == today.month &&
                              date.day == today.day;

                          Color cellColor;
                          if (isFuture) {
                            cellColor = isDark
                                ? Colors.white.withValues(alpha: 0.03)
                                : const Color(0xFFE8E8E8);
                          } else if (ratio >= 1.0) {
                            cellColor = TailwindColors.getShade(
                              colorName,
                              1.0,
                              isDark: isDark,
                            );
                          } else if (ratio > 0) {
                            cellColor = TailwindColors.getShade(
                              colorName,
                              ratio,
                              isDark: isDark,
                            );
                          } else {
                            cellColor = isDark
                                ? Colors.white.withValues(alpha: 0.07)
                                : const Color(0xFFD8D8D8);
                          }

                          return Container(
                            height: clampedSize,
                            margin: EdgeInsets.only(
                              bottom: dayIndex < 6 ? spacing : 0,
                              right: 0.75,
                              left: 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: cellColor,
                              borderRadius: BorderRadius.circular(2),
                              border: (isToday && provider.highlightCurrentDay)
                                  ? Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.75)
                                          : Colors.black.withAlpha(100),
                                      width: 1,
                                    )
                                  : null,
                            ),
                          );
                        }),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
