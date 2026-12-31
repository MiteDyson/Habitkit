import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_provider.dart';
import '../theme/app_theme.dart';

/// High-performance GitHub-style week-column heatmap grid rendered with [CustomPainter].
/// Draws all cells in a single canvas pass instead of hundreds of nested widgets.
class HabitGrid extends StatelessWidget {
  final Habit habit;
  final int numberOfWeeks;
  final double cellSpacing;
  final double cellSize;
  final bool fadeLeftEdge;
  final Function(DateTime date)? onCellTap;
  final bool showNoteDots;
  final bool hollowNoteDots;

  const HabitGrid({
    super.key,
    required this.habit,
    this.numberOfWeeks = 26,
    this.cellSpacing = 2.5,
    this.cellSize = 11.5,
    this.fadeLeftEdge = true,
    this.onCellTap,
    this.showNoteDots = true,
    this.hollowNoteDots = false,
  });

  static final Map<String, List<List<DateTime>>> _weeksCache = {};

  List<List<DateTime>> _getWeeksArray(bool weekStartsOnSunday) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cacheKey =
        '${today.year}-${today.month}-${today.day}_${numberOfWeeks}_$weekStartsOnSunday';

    final cached = _weeksCache[cacheKey];
    if (cached != null) return cached;

    final dayOfWeek = today.weekday; // 1=Mon..7=Sun
    final daysFromWeekStart =
        weekStartsOnSunday ? (dayOfWeek % 7) : (dayOfWeek - 1);
    final currentWeekStart = DateTime(today.year, today.month, today.day - daysFromWeekStart);

    final weeks = <List<DateTime>>[];
    for (int weekOffset = 0; weekOffset < numberOfWeeks; weekOffset++) {
      final weekStart =
          DateTime(currentWeekStart.year, currentWeekStart.month,
          currentWeekStart.day - weekOffset * 7);
      weeks.add(List.generate(7, (d) => DateTime(weekStart.year, weekStart.month, weekStart.day + d)));
    }

    final result = weeks.reversed.toList();
    // Keep cache tiny
    if (_weeksCache.length > 8) _weeksCache.clear();
    _weeksCache[cacheKey] = result;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlightCurrentDay =
        context.select<HabitProvider, bool>((p) => p.highlightCurrentDay);
    final weekStartsOnSunday =
        context.select<HabitProvider, bool>((p) => p.weekStartsSunday);
    final weeks = _getWeeksArray(weekStartsOnSunday);

    final totalWidth =
        weeks.length * cellSize + (weeks.length - 1) * cellSpacing;
    final totalHeight = 7 * cellSize + 6 * cellSpacing;

    Widget gridCanvas = SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: onCellTap == null
            ? null
            : (details) {
                final stride = cellSize + cellSpacing;
                final wIdx = (details.localPosition.dx / stride).floor();
                final dIdx = (details.localPosition.dy / stride).floor();
                if (wIdx < 0 || wIdx >= weeks.length || dIdx < 0 || dIdx >= 7) {
                  return;
                }
                final date = weeks[wIdx][dIdx];
                if (!date.isAfter(today)) {
                  onCellTap!(date);
                }
              },
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(totalWidth, totalHeight),
            painter: _HabitGridPainter(
              habit: habit,
              weeks: weeks,
              today: today,
              cellSize: cellSize,
              cellSpacing: cellSpacing,
              isDark: isDark,
              highlightCurrentDay: highlightCurrentDay,
              showNoteDots: showNoteDots,
              hollowNoteDots: hollowNoteDots,
            ),
          ),
        ),
      ),
    );

    final gridScroll = SizedBox(
      height: totalHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: gridCanvas,
      ),
    );

    if (!fadeLeftEdge) return gridScroll;

    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.white,
          Colors.white,
        ],
        stops: [0.0, 0.09, 1.0],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: gridScroll,
    );
  }
}

class _HabitGridPainter extends CustomPainter {
  final Habit habit;
  final List<List<DateTime>> weeks;
  final DateTime today;
  final double cellSize;
  final double cellSpacing;
  final bool isDark;
  final bool highlightCurrentDay;
  final bool showNoteDots;
  final bool hollowNoteDots;

  _HabitGridPainter({
    required this.habit,
    required this.weeks,
    required this.today,
    required this.cellSize,
    required this.cellSpacing,
    required this.isDark,
    required this.highlightCurrentDay,
    required this.showNoteDots,
    required this.hollowNoteDots,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stride = cellSize + cellSpacing;
    final radius = const Radius.circular(3.5);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final baseColor =
        TailwindColors.getBaseColor(habit.colorName, isDark: isDark);
    final futureColor = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : const Color(0xFFE0E0E0).withAlpha(110);
    final emptyColor = isDark
        ? baseColor.withAlpha(24)
        : TailwindColors.getShade(habit.colorName, 0.0, isDark: false);

    final todayBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.72)
          : Colors.black.withAlpha(120);

    final futureBorderPaint = !isDark
        ? (Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = const Color(0xFFCCCCCC))
        : null;

    final noteDotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = hollowNoteDots
          ? (isDark ? const Color(0xFF141416) : Colors.white)
          : Colors.white.withAlpha(210);

    for (int w = 0; w < weeks.length; w++) {
      final week = weeks[w];
      final x = w * stride;
      for (int d = 0; d < 7; d++) {
        final date = week[d];
        final y = d * stride;
        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);
        final rrect = RRect.fromRectAndRadius(rect, radius);
        final isFuture = date.isAfter(today);
        final isToday = date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;

        final entry = habit.entries[
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'];

        if (isFuture) {
          fillPaint.color = futureColor;
        } else if (entry == null) {
          fillPaint.color = emptyColor;
        } else if (entry.status == HabitStatus.done) {
          fillPaint.color = baseColor;
        } else if (entry.status == HabitStatus.missed ||
            entry.currentCompletions > 0) {
          final ratio = habit.goalCount > 0
              ? (entry.currentCompletions / habit.goalCount).clamp(0.0, 1.0)
              : 0.0;
          fillPaint.color = TailwindColors.getShade(
            habit.colorName,
            ratio > 0 ? ratio : 0.15,
            isDark: isDark,
          );
        } else {
          fillPaint.color = emptyColor;
        }

        canvas.drawRRect(rrect, fillPaint);

        if (isToday && highlightCurrentDay) {
          canvas.drawRRect(rrect, todayBorderPaint);
        } else if (futureBorderPaint != null && isFuture) {
          canvas.drawRRect(rrect, futureBorderPaint);
        }

        if (showNoteDots &&
            entry != null &&
            entry.note != null &&
            entry.note!.isNotEmpty) {
          if (hollowNoteDots) {
            canvas.drawCircle(
              rect.center,
              cellSize * 0.21,
              noteDotPaint,
            );
          } else {
            canvas.drawCircle(
              Offset(rect.right - 2.7, rect.bottom - 2.7),
              1.5,
              noteDotPaint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HabitGridPainter oldDelegate) {
    return true;
  }
}
