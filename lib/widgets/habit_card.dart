import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../screens/habit/add_habit_screen.dart';
import '../screens/habit/habit_notes_screen.dart';
import '../state/habit_provider.dart';

import '../widgets/habit_grid.dart';
import '../theme/app_theme.dart';
import 'day_detail_sheet.dart';
import 'habit_detail_sheet.dart';
import 'themed_card.dart';

class HabitCard extends StatelessWidget {
  final String habitId;
  final int? viewModeOverride;

  const HabitCard({
    super.key,
    required this.habitId,
    this.viewModeOverride,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final matches = provider.habits.where((h) => h.id == habitId);
    if (matches.isEmpty) return const SizedBox.shrink(); // Just removed
    final habit = matches.first;
    final entry = habit.getEntry(DateTime.now());
    final effectiveViewMode = viewModeOverride ?? provider.viewMode;
    
    final isDone = entry.status == HabitStatus.done;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayColor = isDark
        ? TailwindColors.getBaseColor(habit.colorName, isDark: true)
        : habit.color;
    final iconSize = effectiveViewMode == 0 ? 32.0 : 42.0;

    final quickCompleteBtn = GestureDetector(
      onTap: () => provider.toggleTodayCompletion(habit.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        width: iconSize,
        height: iconSize,
        decoration: BoxDecoration(
          color: isDone
              ? displayColor
              : isDark
                  ? (habit.goalCount > 1
                      ? Colors.transparent
                      : const Color(0xFF1f1f22))
                  : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(14),
          border: isDone || (isDark && habit.goalCount > 1)
              ? null
              : Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFE0E0E0),
                  width: 1.2,
                ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
          child: isDone
              ? Icon(
                  LucideIcons.check300,
                  key: const ValueKey('check_done'),
                  size: effectiveViewMode == 0 ? 18 : 22,
                  color: isDark ? const Color(0xFF111113) : Colors.white,
                )
              : (habit.goalCount > 1)
                  ? Stack(
                      key: const ValueKey('progress_ring'),
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: iconSize - 2,
                          height: iconSize - 2,
                          child: CustomPaint(
                            painter: SegmentedCircularProgressPainter(
                              totalSegments: habit.goalCount,
                              completedSegments: entry.currentCompletions,
                              activeColor: displayColor,
                              inactiveColor: isDark
                                  ? displayColor.withValues(alpha: 0.22)
                                  : habit.color.withValues(alpha: 0.2),
                              strokeWidth: 3.2,
                              spacing: 0.18,
                            ),
                          ),
                        ),
                        Icon(
                          LucideIcons.plus300,
                          size: iconSize == 32.0 ? 16 : 20,
                          color: isDark ? const Color(0xFFb5b5bb) : Colors.black,
                        ),
                      ],
                    )
                  : Icon(
                      LucideIcons.check300,
                      key: const ValueKey('check_pending'),
                      size: iconSize == 32.0 ? 18 : 21,
                      color: isDark
                          ? displayColor.withValues(alpha: 0.75)
                          : habit.color,
                    ),
        ),
      ),
    );

    final darkCardGradient = isDark
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFF151517), displayColor, context.read<HabitProvider>().tint(0.14))!,
              const Color(0xFF151517),
            ],
            stops: const [0.0, 0.55],
          )
        : null;
    final darkCardBorder = isDark
        ? Border.all(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          )
        : null;

    if (effectiveViewMode == 0) {
      // Grid View
      return GestureDetector(
        onTap: () => _showHabitPopup(context, habit),
        child: ThemedCard(
          padding: const EdgeInsets.all(14),
          gradient: darkCardGradient,
          border: darkCardBorder,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            color: displayColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            habit.iconData,
                            size: 20,
                            color: displayColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  quickCompleteBtn,
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 200,
                      child: HabitGrid(
                        habit: habit,
                        numberOfWeeks: 12,
                        showNoteDots: false,
                        onCellTap: (date) {
                          showDayDetailSheet(context, habit, date);
                        },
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

    // List View (1) or Detailed View (2)
    return GestureDetector(
      onTap: () => _showHabitPopup(context, habit),
      child: ThemedCard(
        margin: EdgeInsets.only(bottom: effectiveViewMode == 2 ? 6 : 12),
        gradient: effectiveViewMode == 1 ? darkCardGradient : null,
        border: effectiveViewMode == 1 ? darkCardBorder : null,
        borderRadius: BorderRadius.circular(effectiveViewMode == 1 ? 22 : 16),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  14,
                  effectiveViewMode == 2 ? 12.0 : 14.0,
                  14,
                  effectiveViewMode == 1 ? 12.0 : (effectiveViewMode == 2 ? 12.0 : 16.0)),
              child: Row(
                children: [
                  Container(
                    width: effectiveViewMode == 2 ? 40 : iconSize,
                    height: effectiveViewMode == 2 ? 40 : iconSize,
                    decoration: BoxDecoration(
                      color: displayColor.withValues(alpha: effectiveViewMode == 2 ? 0.15 : 0.18),
                      borderRadius: BorderRadius.circular(effectiveViewMode == 2 ? 10 : 13),
                    ),
                    child: Icon(
                      habit.iconData,
                      size: 21,
                      color: effectiveViewMode == 2
                          ? (isDark ? Colors.white : habit.color)
                          : displayColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: effectiveViewMode == 2 ? 15 : 16.5,
                            fontWeight: effectiveViewMode == 2 ? FontWeight.w500 : FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        if (habit.description.isNotEmpty && effectiveViewMode != 2) ...[
                          const SizedBox(height: 2),
                          Text(
                            habit.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark
                                  ? const Color(0xFF8e8e93)
                                  : const Color(0xFF777777),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                  if (effectiveViewMode == 2) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final date = DateTime.now().subtract(Duration(days: 4 - index));
                        final hEntry = habit.getEntry(date);
                        final isFuture = date.isAfter(DateTime.now());
                        final completionRatio = habit.getCompletionRatio(date);
                        
                        Color cellColor;
                        if (isFuture) {
                          cellColor = isDark ? habit.color.withValues(alpha: 0.05) : const Color(0xFFE0E0E0).withAlpha(128);
                        } else if (hEntry.status == HabitStatus.done) {
                          cellColor = TailwindColors.getShade(habit.colorName, 1.0, isDark: isDark);
                        } else if (hEntry.status == HabitStatus.missed || hEntry.currentCompletions > 0) {
                          cellColor = TailwindColors.getShade(habit.colorName, completionRatio > 0 ? completionRatio : 0.08, isDark: isDark);
                        } else {
                          cellColor = TailwindColors.getShade(habit.colorName, isDark ? 0.08 : 0.15, isDark: isDark);
                        }

                        final isToday = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
                        final highlightCurrentDay = provider.highlightCurrentDay;
                        final dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];

                        Widget cellWidget;
                        if (!isDark && isToday && highlightCurrentDay) {
                          cellWidget = Container(
                            width: 24,
                            height: 24,
                            padding: const EdgeInsets.all(1.5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: isDark ? Colors.white : Colors.black, width: 1.0),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: cellColor,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: isDark ? Colors.white : Colors.black, width: 1.0),
                              ),
                            ),
                          );
                        } else {
                          cellWidget = Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: cellColor,
                              borderRadius: BorderRadius.circular(6),
                              border: (!isDark)
                                  ? Border.all(color: isDark ? Colors.white : Colors.black, width: 1.0)
                                  : ((isToday && highlightCurrentDay)
                                      ? Border.all(color: isDark ? Colors.white.withAlpha(153) : Colors.black.withAlpha(100), width: 1.5)
                                      : null),
                            ),
                          );
                        }

                        return Padding(
                          padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                dayName,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Colors.white : const Color(0xFF666666),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              cellWidget,
                            ],
                          ),
                        );
                      }),
                    ),
                  ] else
                    quickCompleteBtn,
                ],
              ),
            ),
            if (effectiveViewMode == 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 14, 14),
                child: HabitGrid(
                  habit: habit,
                  cellSize: 11.2,
                  cellSpacing: 2.5,
                  fadeLeftEdge: true,
                  onCellTap: (date) {
                    showDayDetailSheet(context, habit, date);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showHabitPopup(BuildContext context, Habit habit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: Provider.of<HabitProvider>(context, listen: false),
          child: _HabitPopupContent(habitId: habit.id, parentContext: context),
        );
      },
    );
  }
}

class _HabitPopupContent extends StatelessWidget {
  final String habitId;
  final BuildContext parentContext;

  const _HabitPopupContent({required this.habitId, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    final habit = context.select<HabitProvider, Habit?>((p) {
      final h = p.habits.where((h) => h.id == habitId);
      return h.isNotEmpty ? h.first : null;
    });

    if (habit == null) return const SizedBox.shrink();

    final provider = context.read<HabitProvider>();
    final today = DateTime.now();
    final entry = habit.getEntry(today);
    final isDone = entry.status == HabitStatus.done;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String completeText = habit.goalCount > 1 
      ? (isDone ? 'Completed' : '${entry.currentCompletions}/${habit.goalCount} Complete')
      : (isDone ? 'Completed' : 'Complete');

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(habit.iconData, size: 15, color: habit.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    habit.name,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF242424)
                          : const Color(0xFFE8E8E8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.x300,
                      size: 14,
                      color: isDark
                          ? const Color(0xFFaaaaaa)
                          : const Color(0xFF666666),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HabitGrid(
              habit: habit,
              onCellTap: (date) {
                Navigator.pop(context);
                showDayDetailSheet(context, habit, date);
              },
            ),
            const SizedBox(height: 14),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          provider.toggleTodayCompletion(habit.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                              color: isDone
                                  ? habit.color
                                  : isDark
                                      ? habit.color.withValues(alpha: 0.1)
                                      : habit.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.checkCircle2300,
                                size: 16,
                                color: isDone
                                    ? Colors.black
                                    : isDark
                                        ? const Color(0xFFaaaaaa)
                                        : const Color(0xFF666666),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                completeText,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDone
                                      ? Colors.black
                                      : isDark
                                          ? const Color(0xFFaaaaaa)
                                          : const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: isDone ? Color.lerp(habit.color, Colors.black, 0.2) : (isDark ? habit.color.withValues(alpha: 0.1) : habit.color.withValues(alpha: 0.15)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        habit.interval.name.replaceFirst(habit.interval.name[0], habit.interval.name[0].toUpperCase()),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDone ? Colors.white : (isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: isDone ? Color.lerp(habit.color, Colors.black, 0.4) : (isDark ? habit.color.withValues(alpha: 0.1) : habit.color.withValues(alpha: 0.15)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.flame300, size: 16, color: isDone ? Colors.white : (isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666))),
                          const SizedBox(width: 4),
                          Text(
                            '${provider.getCurrentStreak(habitId: habit.id)}',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDone ? Colors.white : (isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666))),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _actionBtn(context, LucideIcons.calendar300, () {
                      Navigator.pop(context);
                      showHabitDetailSheet(parentContext, habit);
                    }),
                    const SizedBox(width: 12),
                    _actionBtn(context, LucideIcons.notebookPen300, () {
                      Navigator.pop(context);
                      Navigator.push(
                        parentContext,
                        MaterialPageRoute(
                          builder: (_) => HabitNotesScreen(habitId: habit.id),
                        ),
                      );
                    }),
                    const SizedBox(width: 12),
                    _actionBtn(context, LucideIcons.pencil300, () {
                      Navigator.pop(context);
                      Navigator.push(parentContext, MaterialPageRoute(builder: (_) => AddHabitScreen(habitToEdit: habit)));
                    }),
                    const SizedBox(width: 12),
                    _actionBtn(context, LucideIcons.trash2300, () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          title: Text('Attention', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.w600)),
                          content: Text('Do you really want to archive this habit?', 
                            style: TextStyle(color: isDark ? const Color(0xFFcccccc) : const Color(0xFF666666))),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                provider.archiveHabit(habit.id);
                                Navigator.pop(ctx);
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFdb707b), // Pinkish red
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Archive', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(BuildContext context, IconData icon, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : const Color(0xFFE8E8E8),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
        ),
      ),
    );
  }
}

class SegmentedCircularProgressPainter extends CustomPainter {
  final int totalSegments;
  final int completedSegments;
  final Color activeColor;
  final Color inactiveColor;
  final double strokeWidth;
  final double spacing; // angle in radians

  SegmentedCircularProgressPainter({
    required this.totalSegments,
    required this.completedSegments,
    required this.activeColor,
    required this.inactiveColor,
    required this.strokeWidth,
    this.spacing = 0.15,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) & 
                 Size(size.width - strokeWidth, size.height - strokeWidth);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double segmentAngle = (2 * math.pi - (totalSegments * spacing)) / totalSegments;
    
    // Start at top (which is -pi/2). Add half spacing so segments are balanced.
    double currentAngle = -math.pi / 2 + (spacing / 2);

    for (int i = 0; i < totalSegments; i++) {
      paint.color = i < completedSegments ? activeColor : inactiveColor;
      canvas.drawArc(rect, currentAngle, segmentAngle, false, paint);
      currentAngle += segmentAngle + spacing;
    }
  }

  @override
  bool shouldRepaint(covariant SegmentedCircularProgressPainter oldDelegate) {
    return oldDelegate.totalSegments != totalSegments ||
           oldDelegate.completedSegments != completedSegments ||
           oldDelegate.activeColor != activeColor ||
           oldDelegate.inactiveColor != inactiveColor ||
           oldDelegate.strokeWidth != strokeWidth ||
           oldDelegate.spacing != spacing;
  }
}
