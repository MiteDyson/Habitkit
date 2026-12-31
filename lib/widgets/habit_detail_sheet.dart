import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

import '../models/habit.dart';
import '../state/habit_provider.dart';
import '../screens/habit/habit_history_screen.dart';

import 'habit_card.dart'; // To use SegmentedCircularProgressPainter
import 'themed_card.dart';

void showHabitDetailSheet(BuildContext context, Habit habit) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => HabitHistoryScreen(habitId: habit.id),
    ),
  );
}

class HabitDetailSheet extends StatefulWidget {
  final String habitId;

  const HabitDetailSheet({super.key, required this.habitId});

  @override
  State<HabitDetailSheet> createState() => _HabitDetailSheetState();
}

class _HabitDetailSheetState extends State<HabitDetailSheet> {
  DateTime _currentMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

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

  int _daysInMonth(DateTime date) {
    var firstDayThisMonth = DateTime(date.year, date.month, date.day);
    var firstDayNextMonth = DateTime(
      firstDayThisMonth.year,
      firstDayThisMonth.month + 1,
      firstDayThisMonth.day,
    );
    return firstDayNextMonth.difference(firstDayThisMonth).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<HabitProvider>();
    final habit = provider.habits.firstWhere((h) => h.id == widget.habitId);

    // Build calendar grid data
    final daysInMonth = _daysInMonth(_currentMonth);
    // WeekStartsOnSunday setting
    final startsOnSunday = provider.weekStartsSunday;
    int firstWeekday = _currentMonth.weekday; // 1=Mon...7=Sun

    int emptyPrefixDays;
    if (startsOnSunday) {
      // If starts on sunday, Sunday=first col.
      // weekday: Mon=1, Tue=2... Sun=7
      emptyPrefixDays = firstWeekday == 7 ? 0 : firstWeekday;
    } else {
      // Starts on Monday
      emptyPrefixDays = firstWeekday - 1;
    }

    final totalSlots = emptyPrefixDays + daysInMonth;
    final rows = (totalSlots / 7).ceil();

    return ThemedCard(
      color: isDark ? const Color(0xFF151515) : Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF333333) : const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [


                  // Month Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          LucideIcons.chevronLeft300,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onPressed: _previousMonth,
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_currentMonth),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          LucideIcons.chevronRight300,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Days of week header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _buildDaysOfWeek(startsOnSunday, isDark),
                  ),
                  const SizedBox(height: 12),

                  // Calendar Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: rows * 7,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1.0,
                    ),
                    itemBuilder: (context, index) {
                      if (index < emptyPrefixDays || index >= emptyPrefixDays + daysInMonth) {
                        return const SizedBox.shrink(); // Empty slot
                      }

                      final dayNumber = index - emptyPrefixDays + 1;
                      final date = DateTime(
                        _currentMonth.year,
                        _currentMonth.month,
                        dayNumber,
                      );

                      final isToday =
                          date.year == DateTime.now().year &&
                          date.month == DateTime.now().month &&
                          date.day == DateTime.now().day;
                      final isFuture = date.isAfter(DateTime.now());

                      final entry = habit.getEntry(date);
                      final isCompleted = entry.currentCompletions > 0;

                      return GestureDetector(
                        onTap: () {
                          if (isFuture) return;
                          provider.toggleCompletionForDate(habit.id, date);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                if (habit.goalCount > 1 && !isFuture)
                                  SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: CustomPaint(
                                      painter: SegmentedCircularProgressPainter(
                                        totalSegments: habit.goalCount,
                                        completedSegments: entry.currentCompletions,
                                        activeColor: habit.color,
                                        inactiveColor: isDark 
                                            ? habit.color.withValues(alpha: 0.15) 
                                            : habit.color.withValues(alpha: 0.2),
                                        strokeWidth: 2.5,
                                        spacing: 0.2,
                                      ),
                                    ),
                                  ),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: isToday
                                        ? Border.all(
                                            color: isDark ? Colors.white : Colors.black,
                                            width: 1,
                                          )
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                      color: isFuture
                                          ? (isDark ? const Color(0xFF555555) : const Color(0xFFDDDDDD))
                                          : (isDark ? const Color(0xFFDDDDDD) : const Color(0xFF333333)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (habit.goalCount == 1) ...[
                              const SizedBox(height: 4),
                              // Completion dot
                              Container(
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted ? habit.color : Colors.transparent,
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'Tap dates to add or remove completions',
                      style: TextStyle(
                        fontSize: 13,
                        color:
                            isDark
                                ? const Color(0xFFaaaaaa)
                                : const Color(0xFF666666),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDaysOfWeek(bool startsOnSunday, bool isDark) {
    final days = startsOnSunday 
        ? ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return days.map((day) {
      return Expanded(
        child: Center(
          child: Text(
            day,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? const Color(0xFF666666) : const Color(0xFF999999),
            ),
          ),
        ),
      );
    }).toList();
  }
}
