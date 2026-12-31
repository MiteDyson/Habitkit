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

class HabitNotesScreen extends StatelessWidget {
  final String habitId;

  const HabitNotesScreen({super.key, required this.habitId});

  DateTime? _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final match = provider.habits.where((h) => h.id == habitId);
    if (match.isEmpty) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final habit = match.first;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayColor = isDark
        ? TailwindColors.getBaseColor(habit.colorName, isDark: true)
        : habit.color;
    final today = DateTime.now();

    // Collect all entries with non-empty notes, newest first
    final noteEntries = <MapEntry<DateTime, HabitEntry>>[];
    for (final e in habit.entries.entries) {
      final text = e.value.note?.trim() ?? '';
      if (text.isEmpty) continue;
      final date = _parseDateKey(e.key);
      if (date != null) {
        noteEntries.add(MapEntry(date, e.value));
      }
    }
    noteEntries.sort((a, b) => b.key.compareTo(a.key));

    // Build month labels across the last ~25 weeks for the header strip
    final now = DateTime(today.year, today.month, today.day);
    final monthLabels = _recentMonths(now, 6);

    final bgDecoration = isDark
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(const Color(0xFF0d0d0f), displayColor, context.read<HabitProvider>().tint(0.14))!,
                const Color(0xFF0d0d0f),
              ],
              stops: const [0.0, 0.34],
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
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1c1c1f)
                              : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black,
                            width: isDark ? 1 : 2,
                          ),
                        ),
                        child: Icon(
                          LucideIcons.chevronLeft300,
                          size: 19,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: displayColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        habit.iconData,
                        size: 19,
                        color: displayColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : Colors.black,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            habit.name,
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
                    GestureDetector(
                      onTap: () => showDayDetailSheet(context, habit, now),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1c1c1f)
                              : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black,
                            width: isDark ? 1 : 2,
                          ),
                        ),
                        child: Icon(
                          LucideIcons.plus300,
                          size: 19,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Heatmap with hollow dots for days with notes
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 28, bottom: 4, right: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          height: 10.8 * 7 + 2.4 * 6,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _weekdayLabel('Tue', isDark),
                              _weekdayLabel('Thu', isDark),
                              _weekdayLabel('Sat', isDark),
                            ],
                          ),
                        ),
                        Expanded(
                          child: HabitGrid(
                            habit: habit,
                            cellSize: 10.8,
                            cellSpacing: 2.4,
                            fadeLeftEdge: false,
                            showNoteDots: true,
                            hollowNoteDots: true,
                            onCellTap: (date) =>
                                showDayDetailSheet(context, habit, date),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Notes list
              Expanded(
                child: noteEntries.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: displayColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  LucideIcons.notebookPen300,
                                  color: displayColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'No notes yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tap + above or any day in the grid to add a reflection.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: isDark
                                      ? const Color(0xFF8e8e93)
                                      : const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
                        itemCount: noteEntries.length,
                        itemBuilder: (context, index) {
                          final item = noteEntries[index];
                          final date = item.key;
                          final noteText = item.value.note!.trim();
                          final isToday = _isSameDay(date, now);
                          final dateLabel = isToday
                              ? 'Today'
                              : DateFormat('EEE, MMM d, yyyy').format(date);

                          return GestureDetector(
                            onTap: () =>
                                showDayDetailSheet(context, habit, date),
                            child: ThemedCard(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.fromLTRB(16, 13, 14, 14),
                              color: isDark
                                  ? const Color(0xFF151517)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: isDark
                                  ? Border.all(
                                      color: isToday
                                          ? displayColor.withValues(alpha: 0.78)
                                          : Colors.white.withValues(alpha: 0.07),
                                      width: isToday ? 1.3 : 1.0,
                                    )
                                  : null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 6.5,
                                        height: 6.5,
                                        decoration: BoxDecoration(
                                          color: isToday
                                              ? displayColor
                                              : displayColor.withValues(alpha: 0.45),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          dateLabel,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isToday
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isToday
                                                ? (isDark
                                                    ? Colors.white
                                                    : Colors.black)
                                                : (isDark
                                                    ? const Color(0xFF8e8e93)
                                                    : const Color(0xFF666666)),
                                          ),
                                        ),
                                      ),
                                      if (isToday)
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: displayColor.withValues(alpha: 0.14),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            LucideIcons.pencil300,
                                            size: 13,
                                            color: displayColor,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    noteText,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      height: 1.38,
                                      color: isDark
                                          ? const Color(0xFFf2f2f7)
                                          : const Color(0xFF222222),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _weekdayLabel(String text, bool isDark) {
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
