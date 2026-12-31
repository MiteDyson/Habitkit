import 'dart:ui';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/day_detail_sheet.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/habit_detail_sheet.dart';
import '../../widgets/themed_card.dart';
import '../habit/add_habit_screen.dart';
import '../stats/stats_screen.dart';
import '../settings/settings_screen.dart';
import '../../utils/category_icons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _easterEggTaps = 0;
  bool _easterEggActive = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HabitProvider>();
    final viewMode = context.select<HabitProvider, int>((p) => p.viewMode);
    final showViewModeBar = context.select<HabitProvider, bool>(
      (p) => p.showViewModeBar,
    );
    final habitIdsStr = context.select<HabitProvider, String>(
      (p) => p.filteredHabits.map((h) => h.id).join(','),
    );
    final habitIds = habitIdsStr.isEmpty ? <String>[] : habitIdsStr.split(',');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child:
                  viewMode == 0
                      ? CustomScrollView(
                        key: const ValueKey('grid_view'),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Builder(
                              builder:
                                  (ctx) => _buildHeader(
                                    ctx,
                                    ctx.watch<HabitProvider>(),
                                    isDark,
                                  ),
                            ),
                          ),
                          habitIds.isEmpty
                              ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    'Add a habit by clicking on +',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          isDark
                                              ? const Color(0xFF888888)
                                              : const Color(0xFF999999),
                                    ),
                                  ),
                                ),
                              )
                              : SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  0,
                                  12,
                                  96,
                                ),
                                sliver: isDark
                                    ? SliverGrid(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3,
                                            crossAxisSpacing: 8,
                                            mainAxisSpacing: 8,
                                            childAspectRatio: 0.78,
                                          ),
                                      delegate: SliverChildBuilderDelegate((
                                        ctx,
                                        index,
                                      ) {
                                        return _buildMonthlyTile(
                                          ctx,
                                          habitIds[index],
                                        );
                                      }, childCount: habitIds.length),
                                    )
                                    : SliverGrid(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10,
                                            childAspectRatio: 1.1,
                                          ),
                                      delegate: SliverChildBuilderDelegate((
                                        ctx,
                                        index,
                                      ) {
                                        return HabitCard(
                                          habitId: habitIds[index],
                                          viewModeOverride: 0,
                                        );
                                      }, childCount: habitIds.length),
                                    ),
                              ),
                        ],
                      )
                      : CustomScrollView(
                        key: ValueKey('list_view_$viewMode'),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Builder(
                              builder:
                                  (ctx) => _buildHeader(
                                    ctx,
                                    ctx.watch<HabitProvider>(),
                                    isDark,
                                  ),
                            ),
                          ),
                          habitIds.isEmpty
                              ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    'Add a habit by clicking on +',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          isDark
                                              ? const Color(0xFF888888)
                                              : const Color(0xFF999999),
                                    ),
                                  ),
                                ),
                              )
                              : (viewMode == 2 && isDark)
                                  ? SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      0,
                                      12,
                                      96,
                                    ),
                                    sliver: SliverToBoxAdapter(
                                      child: _buildCompactCard(
                                        context,
                                        isDark,
                                      ),
                                    ),
                                  )
                                  : SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      0,
                                      12,
                                      96,
                                    ),
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate((
                                        ctx,
                                        index,
                                      ) {
                                        return HabitCard(
                                          habitId: habitIds[index],
                                          viewModeOverride: viewMode,
                                        );
                                      }, childCount: habitIds.length),
                                    ),
                                  ),
                        ],
                      ),
            ),

            // Floating view mode tabs
            if (showViewModeBar)
              Positioned(
                bottom: 18,
                left: 0,
                right: 0,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: isDark ? 16 : 0,
                        sigmaY: isDark ? 16 : 0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF282830).withValues(alpha: 0.62)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.14)
                                : const Color(0xFFE0E0E0),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.16),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _viewTab(
                              context,
                              LucideIcons.layoutGrid300,
                              1,
                              provider,
                            ),
                            const SizedBox(width: 2),
                            _viewTab(
                              context,
                              LucideIcons.listChecks300,
                              2,
                              provider,
                            ),
                            const SizedBox(width: 2),
                            _viewTab(
                              context,
                              LucideIcons.grid2x2300,
                              0,
                              provider,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    HabitProvider provider,
    bool isDark,
  ) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              GestureDetector(
                onTap:
                    () => Navigator.push(
                      context,
                      createSmoothRoute(const SettingsScreen()),
                    ),
                child: isDark
                    ? Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1c1c1f),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.settings300,
                        color: Color(0xFFe5e5ea),
                        size: 19,
                      ),
                    )
                    : const Icon(
                      LucideIcons.settings300,
                      color: Colors.black,
                      size: 24,
                    ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  _easterEggTaps++;
                  if (_easterEggTaps >= 5) {
                    setState(() {
                      _easterEggActive = !_easterEggActive;
                      _easterEggTaps = 0;
                    });
                  }
                },
                child:
                    _easterEggActive
                        ? Icon(
                          LucideIcons.cat100,
                          color: isDark ? Colors.white : Colors.black,
                          size: 26,
                        )
                        : RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'Habit',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              TextSpan(
                                text: 'Kit',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFF9B98FF)
                                      : AppTheme.purple,
                                ),
                              ),
                            ],
                          ),
                        ),
              ),
              const Spacer(),
              GestureDetector(
                onTap:
                    () => Navigator.push(
                      context,
                      createSmoothRoute(const StatsScreen()),
                    ),
                child: isDark
                    ? Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1c1c1f),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.barChart2300,
                        color: Color(0xFFe5e5ea),
                        size: 18,
                      ),
                    )
                    : const Icon(
                      LucideIcons.barChart300,
                      color: Colors.black,
                      size: 24,
                    ),
              ),
              SizedBox(width: isDark ? 10 : 14),
              GestureDetector(
                onTap:
                    () => Navigator.push(
                      context,
                      createSmoothRoute(const AddHabitScreen()),
                    ),
                child: isDark
                    ? Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Color(0xFF9B98FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.plus300,
                        color: Colors.white,
                        size: 20,
                      ),
                    )
                    : const Icon(
                      LucideIcons.plusCircle300,
                      color: Colors.black,
                      size: 24,
                    ),
              ),
            ],
          ),
        ),

        // Category tabs
        if (provider.showCategoryFilter)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    ...provider.habits.expand((h) => h.categories).toSet().map((
                      cat,
                    ) {
                      final isSelected = provider.activeFilters.contains(cat);
                      final label =
                          cat.isNotEmpty
                              ? cat[0].toUpperCase() + cat.substring(1)
                              : '';
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _filterTab(
                          context,
                          label,
                          getCategoryIcon(cat),
                          isSelected,
                          () => provider.toggleFilter(cat),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _filterTab(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: ThemedCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        color:
            isSelected
                ? AppTheme.purple
                : (isDark ? const Color(0xFF1a1a1a) : Colors.white),
        border: Border.all(
          color:
              isSelected
                  ? AppTheme.purple
                  : (isDark
                      ? const Color(0xFF333333)
                      : const Color(0xFFE0E0E0)),
        ),
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color:
                  isSelected
                      ? Colors.white
                      : (isDark
                          ? const Color(0xFFaaaaaa)
                          : const Color(0xFF666666)),
            ),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color:
                      isSelected
                          ? Colors.white
                          : (isDark
                              ? const Color(0xFFaaaaaa)
                              : const Color(0xFF666666)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTile(BuildContext context, String habitId) {
    final provider = context.watch<HabitProvider>();
    final match = provider.habits.where((h) => h.id == habitId);
    if (match.isEmpty) return const SizedBox.shrink();
    final habit = match.first;
    final displayColor = TailwindColors.getBaseColor(
      habit.colorName,
      isDark: true,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayEntry = habit.getEntry(today);
    final isDoneToday = todayEntry.status == HabitStatus.done;
    final monthLabel = DateFormat('MMM yyyy').format(today);
    final firstOfMonth = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final startsOnSunday = provider.weekStartsSunday;
    final leadingEmpty = startsOnSunday
        ? (firstOfMonth.weekday % 7)
        : (firstOfMonth.weekday - 1);
    final totalSlots = leadingEmpty + daysInMonth;
    final rowCount = (totalSlots / 7).ceil();

    return GestureDetector(
      onTap: () => showHabitDetailSheet(context, habit),
      child: Container(
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFF151517), displayColor, context.read<HabitProvider>().tint(0.1))!,
              const Color(0xFF141416),
            ],
            stops: const [0.0, 0.45],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: circular badge + name/month
            Row(
              children: [
                GestureDetector(
                  onTap: () => provider.toggleTodayCompletion(habit.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDoneToday
                          ? displayColor
                          : (habit.goalCount > 1
                              ? Colors.transparent
                              : const Color(0xFF1f1f22)),
                      shape: BoxShape.circle,
                      border: !isDoneToday && habit.goalCount == 1
                          ? Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                              width: 1,
                            )
                          : null,
                    ),
                    child: isDoneToday
                        ? Icon(
                            habit.iconData,
                            size: 14,
                            color: const Color(0xFF111113),
                          )
                        : habit.goalCount > 1
                            ? Padding(
                                padding: const EdgeInsets.all(2),
                                child: CustomPaint(
                                  painter: SegmentedCircularProgressPainter(
                                    totalSegments: habit.goalCount,
                                    completedSegments:
                                        todayEntry.currentCompletions,
                                    activeColor: displayColor,
                                    inactiveColor: displayColor.withValues(
                                      alpha: 0.22,
                                    ),
                                    strokeWidth: 2.6,
                                    spacing: 0.22,
                                  ),
                                ),
                              )
                            : const Icon(
                                LucideIcons.check300,
                                size: 13,
                                color: Color(0xFF8e8e93),
                              ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        monthLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF7a7a80),
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Mini 7-column monthly dot grid
            Column(
              children: List.generate(rowCount, (r) {
                return Padding(
                  padding: EdgeInsets.only(top: r == 0 ? 0 : 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (c) {
                      final slot = r * 7 + c;
                      final dayNum = slot - leadingEmpty + 1;
                      if (dayNum < 1 || dayNum > daysInMonth) {
                        return const SizedBox(width: 9.5, height: 9.5);
                      }
                      final date = DateTime(today.year, today.month, dayNum);
                      final isToday = dayNum == today.day;
                      final isFuture = date.isAfter(today);
                      final entry = habit.getEntry(date);
                      final isDone = entry.status == HabitStatus.done ||
                          entry.currentCompletions > 0;

                      final Color dotColor;
                      if (isDone) {
                        dotColor = displayColor;
                      } else if (isFuture) {
                        dotColor = Colors.white.withValues(alpha: 0.05);
                      } else {
                        dotColor = Colors.white.withValues(alpha: 0.08);
                      }

                      return Container(
                        width: 9.5,
                        height: 9.5,
                        decoration: BoxDecoration(
                          color: dotColor,
                          borderRadius: BorderRadius.circular(3),
                          border: isToday && provider.highlightCurrentDay
                              ? Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 1.1,
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context, bool isDark) {
    final provider = context.watch<HabitProvider>();
    final habits = provider.filteredHabits;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = List.generate(
      5,
      (index) => today.subtract(Duration(days: 4 - index)),
    );
    final rangeLabel =
        '${DateFormat('MMM d').format(dates.first).toUpperCase()} — ${DateFormat('MMM d').format(dates.last).toUpperCase()}';
    const dayShort = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    const double cellSize = 31;
    const double cellGap = 6;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF151517),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: const Text(
                  'Last 5 days',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFe5e5ea),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                rangeLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.0,
                  color: Color(0xFF6e6e73),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF151517),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Column(
            children: [
              // Column headers
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 14, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${habits.length} ${habits.length == 1 ? 'HABIT' : 'HABITS'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                          color: Color(0xFF6e6e73),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final date = dates[index];
                        final isToday = index == 4;
                        return Container(
                          width: cellSize,
                          margin: EdgeInsets.only(left: index == 0 ? 0 : cellGap),
                          child: Column(
                            children: [
                              Text(
                                dayShort[date.weekday - 1],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                                  color: isToday
                                      ? Colors.white
                                      : const Color(0xFF8e8e93),
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${date.day}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                  color: isToday
                                      ? Colors.white
                                      : const Color(0xFF8e8e93),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              ...List.generate(habits.length, (hIdx) {
                final habit = habits[hIdx];
                final displayColor = TailwindColors.getBaseColor(
                  habit.colorName,
                  isDark: true,
                );
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => showHabitDetailSheet(context, habit),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: displayColor.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      habit.iconData,
                                      size: 18,
                                      color: displayColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      habit.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (dIdx) {
                              final date = dates[dIdx];
                              final hEntry = habit.getEntry(date);
                              final isToday = dIdx == 4;
                              final isDone = hEntry.status == HabitStatus.done;
                              final isPartial = !isDone &&
                                  habit.goalCount > 1 &&
                                  hEntry.currentCompletions > 0;
                              final showRing = !isDone && habit.goalCount > 1;

                              final cellBg = isDone
                                  ? displayColor
                                  : displayColor.withAlpha(24);

                              Widget inner = Container(
                                decoration: BoxDecoration(
                                  color: showRing
                                      ? displayColor.withAlpha(16)
                                      : cellBg,
                                  borderRadius: BorderRadius.circular(
                                    isToday && provider.highlightCurrentDay
                                        ? 6.5
                                        : 8.5,
                                  ),
                                ),
                                child: showRing
                                    ? Padding(
                                        padding: const EdgeInsets.all(4.5),
                                        child: CustomPaint(
                                          painter: SegmentedCircularProgressPainter(
                                            totalSegments: habit.goalCount,
                                            completedSegments: isPartial
                                                ? hEntry.currentCompletions
                                                : 0,
                                            activeColor: displayColor,
                                            inactiveColor: displayColor
                                                .withValues(alpha: 0.24),
                                            strokeWidth: 2.6,
                                            spacing: 0.22,
                                          ),
                                        ),
                                      )
                                    : null,
                              );

                              return GestureDetector(
                                onTap: () => provider.toggleCompletionForDate(
                                  habit.id,
                                  date,
                                ),
                                onLongPress: () => showDayDetailSheet(
                                  context,
                                  habit,
                                  date,
                                ),
                                child: Container(
                                  width: cellSize,
                                  height: cellSize,
                                  margin: EdgeInsets.only(
                                    left: dIdx == 0 ? 0 : cellGap,
                                  ),
                                  padding: isToday && provider.highlightCurrentDay
                                      ? const EdgeInsets.all(2.2)
                                      : EdgeInsets.zero,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(9.5),
                                    border: isToday && provider.highlightCurrentDay
                                        ? Border.all(
                                            color: Colors.white.withValues(alpha: 0.9),
                                            width: 1.4,
                                          )
                                        : null,
                                  ),
                                  child: inner,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    if (hIdx < habits.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _viewTab(
    BuildContext context,
    IconData icon,
    int mode,
    HabitProvider provider,
  ) {
    final isSelected = provider.viewMode == mode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => provider.setViewMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? (isDark
                      ? Colors.white.withValues(alpha: 0.14)
                      : const Color(0xFFF0F0F0))
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          icon,
          size: 19,
          color:
              isSelected
                  ? (isDark ? Colors.white : Colors.black)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.65)
                      : const Color(0xFF999999)),
        ),
      ),
    );
  }
}

Route createSmoothRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curveAnimation = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curveAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curveAnimation),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 220),
  );
}
