import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/day_detail_sheet.dart';
import '../../widgets/habit_grid.dart';
import '../../widgets/themed_card.dart';
import 'add_habit_screen.dart';
import 'habit_notes_screen.dart';

class HabitHistoryScreen extends StatefulWidget {
  final String habitId;

  const HabitHistoryScreen({super.key, required this.habitId});

  @override
  State<HabitHistoryScreen> createState() => _HabitHistoryScreenState();
}

class _HabitHistoryScreenState extends State<HabitHistoryScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final match = provider.habits.where((h) => h.id == widget.habitId);
    if (match.isEmpty) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final habit = match.first;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayColor = isDark
        ? TailwindColors.getBaseColor(habit.colorName, isDark: true)
        : habit.color;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentStreak = provider.getCurrentStreak(habitId: habit.id);
    final startsOnSunday = provider.weekStartsSunday;
    final monthLabels = _recentMonths(today, 5);

    // Notes summary
    final nonEmptyNotes = habit.entries.entries
        .where((e) => (e.value.note?.trim() ?? '').isNotEmpty)
        .toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    final latestNote = nonEmptyNotes.isNotEmpty
        ? nonEmptyNotes.first.value.note!.trim()
        : null;

    // Calendar days including leading/trailing adjacent month days
    final firstWeekday = _currentMonth.weekday; // 1=Mon..7=Sun
    final leadingDays = startsOnSunday ? (firstWeekday % 7) : (firstWeekday - 1);
    final gridStart = _currentMonth.subtract(Duration(days: leadingDays));
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final totalRows = ((leadingDays + daysInMonth) / 7).ceil();
    final totalCells = totalRows * 7;

    final intervalLabel = habit.interval.name.isEmpty
        ? 'Daily'
        : habit.interval.name[0].toUpperCase() + habit.interval.name.substring(1);

    final bgDecoration = isDark
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(const Color(0xFF0d0d0f), displayColor, context.read<HabitProvider>().tint(0.16))!,
                const Color(0xFF0d0d0f),
              ],
              stops: const [0.0, 0.36],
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
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    _circleButton(
                      isDark,
                      LucideIcons.chevronLeft300,
                      () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    _circleButton(
                      isDark,
                      LucideIcons.squarePen300,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddHabitScreen(habitToEdit: habit),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _circleButton(
                      isDark,
                      LucideIcons.notebookPen300,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HabitNotesScreen(habitId: habit.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero row
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: displayColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              habit.iconData,
                              size: 28,
                              color: displayColor,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  habit.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                                if (habit.description.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    habit.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: isDark
                                          ? const Color(0xFFa0a0a6)
                                          : const Color(0xFF666666),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Mini heatmap card
                      ThemedCard(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        gradient: isDark
                            ? LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color.lerp(
                                    const Color(0xFF141416),
                                    displayColor,
                                    context.read<HabitProvider>().tint(0.1),
                                  )!,
                                  const Color(0xFF141416),
                                ],
                              )
                            : null,
                        color: isDark ? const Color(0xFF141416) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: isDark
                            ? Border.all(
                                color: Colors.white.withValues(alpha: 0.07),
                              )
                            : null,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 30,
                                right: 20,
                                bottom: 5,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: monthLabels
                                    .map(
                                      (m) => Text(
                                        m,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: isDark
                                              ? const Color(0xFF7a7a80)
                                              : const Color(0xFF888888),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 26,
                                  height: 10.2 * 7 + 2.4 * 6,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _smallLabel('Tue', isDark),
                                      _smallLabel('Thu', isDark),
                                      _smallLabel('Sat', isDark),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: HabitGrid(
                                    habit: habit,
                                    cellSize: 10.2,
                                    cellSpacing: 2.4,
                                    fadeLeftEdge: true,
                                    showNoteDots: false,
                                    onCellTap: (date) =>
                                        showDayDetailSheet(context, habit, date),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Streak & Frequency pills
                      Row(
                        children: [
                          _statPill(
                            LucideIcons.flame300,
                            '$currentStreak',
                            displayColor,
                            isDark,
                          ),
                          const SizedBox(width: 8),
                          _statPill(
                            LucideIcons.target300,
                            intervalLabel,
                            displayColor,
                            isDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Monthly Calendar Card
                      ThemedCard(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
                        color: isDark ? const Color(0xFF141416) : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: isDark
                            ? Border.all(
                                color: Colors.white.withValues(alpha: 0.07),
                              )
                            : null,
                        child: Column(
                          children: [
                            // Weekday header
                            Row(
                              children: (startsOnSunday
                                      ? ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                                      : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                                  .map(
                                    (d) => Expanded(
                                      child: Center(
                                        child: Text(
                                          d,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: isDark
                                                ? const Color(0xFF8e8e93)
                                                : const Color(0xFF777777),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: totalCells,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 6,
                                crossAxisSpacing: 5,
                                childAspectRatio: 0.94,
                              ),
                              itemBuilder: (context, index) {
                                final date =
                                    gridStart.add(Duration(days: index));
                                final inMonth =
                                    date.month == _currentMonth.month;
                                final isFuture = date.isAfter(today);
                                final isToday = date.year == today.year &&
                                    date.month == today.month &&
                                    date.day == today.day;
                                final entry = habit.getEntry(date);
                                final isCompleted =
                                    entry.status == HabitStatus.done ||
                                        entry.currentCompletions > 0;
                                final hasNote =
                                    (entry.note?.trim() ?? '').isNotEmpty;

                                return GestureDetector(
                                  onTap: isFuture
                                      ? null
                                      : () => provider.toggleCompletionForDate(
                                            habit.id,
                                            date,
                                          ),
                                  onLongPress: isFuture
                                      ? null
                                      : () => showDayDetailSheet(
                                            context,
                                            habit,
                                            date,
                                          ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? displayColor.withValues(
                                              alpha: isDark ? 0.14 : 0.18,
                                            )
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                      border: isToday
                                          ? Border.all(
                                              color: displayColor.withValues(
                                                alpha: 0.65,
                                              ),
                                              width: 1.2,
                                            )
                                          : null,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${date.day}',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: isToday || isCompleted
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isFuture
                                                ? (isDark
                                                    ? const Color(0xFF3a3a3f)
                                                    : const Color(0xFFCCCCCC))
                                                : inMonth
                                                    ? (isDark
                                                        ? const Color(0xFFf2f2f7)
                                                        : Colors.black)
                                                    : (isDark
                                                        ? const Color(0xFF636368)
                                                        : const Color(0xFFAAAAAA)),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isCompleted
                                                ? displayColor
                                                : (hasNote
                                                    ? displayColor.withValues(
                                                        alpha: 0.5,
                                                      )
                                                    : Colors.transparent),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : const Color(0xFFF3F3F3),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.08)
                                          : Colors.black.withValues(alpha: 0.1),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        LucideIcons.calendar300,
                                        size: 14,
                                        color: isDark
                                            ? const Color(0xFFc7c7cc)
                                            : const Color(0xFF444444),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        DateFormat('MMM yyyy')
                                            .format(_currentMonth),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                _navCircle(
                                  isDark,
                                  LucideIcons.chevronLeft300,
                                  _previousMonth,
                                ),
                                const SizedBox(width: 8),
                                _navCircle(
                                  isDark,
                                  LucideIcons.chevronRight300,
                                  _nextMonth,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'Press and hold a day to add a note',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? const Color(0xFF6e6e73)
                                : const Color(0xFF888888),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Notes card at bottom
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HabitNotesScreen(habitId: habit.id),
                          ),
                        ),
                        child: ThemedCard(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                          color: isDark
                              ? const Color(0xFF141416)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: isDark
                              ? Border.all(
                                  color: Colors.white.withValues(alpha: 0.07),
                                )
                              : null,
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: displayColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  LucideIcons.notebookPen300,
                                  size: 20,
                                  color: displayColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nonEmptyNotes.isEmpty
                                          ? 'No notes yet'
                                          : 'Notes (${nonEmptyNotes.length})',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      latestNote ??
                                          'What went well? What got in the way?',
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
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () =>
                                    showDayDetailSheet(context, habit, today),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: displayColor.withValues(alpha: 0.16),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    LucideIcons.plus300,
                                    size: 18,
                                    color: displayColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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

  Widget _circleButton(bool isDark, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1c1c1f) : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black,
            width: isDark ? 1 : 2,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _navCircle(bool isDark, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : const Color(0xFFF3F3F3),
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isDark ? const Color(0xFFe5e5ea) : Colors.black,
        ),
      ),
    );
  }

  Widget _statPill(IconData icon, String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? color.withValues(alpha: 0.14)
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallLabel(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        color: isDark ? const Color(0xFF7a7a80) : const Color(0xFF888888),
      ),
    );
  }

  List<String> _recentMonths(DateTime now, int count) {
    final labels = <String>[];
    for (int i = count - 1; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      labels.add(DateFormat('MMM').format(d));
    }
    return labels;
  }
}
