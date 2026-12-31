import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'database_service.dart';

/// Background callback executed when a user taps a habit check button on the widget.
@pragma('vm:entry-point')
Future<void> homeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null) return;
  WidgetsFlutterBinding.ensureInitialized();

  if (uri.host == 'toggle') {
    final habitId = uri.queryParameters['id'];
    if (habitId == null || habitId.isEmpty) return;

    try {
      final habits = await DatabaseService.instance.getAllHabits();
      final match = habits.where((h) => h.id == habitId);
      if (match.isEmpty) return;

      final habit = match.first;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dateKey = habit.dateKey(today);
      final entry = habit.getEntry(today);

      if (entry.status == HabitStatus.done) {
        entry.status = HabitStatus.empty;
        entry.currentCompletions = 0;
      } else {
        entry.currentCompletions = (entry.currentCompletions + 1)
            .clamp(1, habit.goalCount > 0 ? habit.goalCount : 1);
        if (entry.currentCompletions >= habit.goalCount) {
          entry.status = HabitStatus.done;
        }
      }
      habit.setEntry(today, entry);
      await DatabaseService.instance.insertEntry(habit.id, dateKey, entry);

      // Re-render both widgets using stored preferences
      final isDark =
          await HomeWidget.getWidgetData<bool>('habit_widget_is_dark') ?? true;
      final viewMode =
          await HomeWidget.getWidgetData<int>('single_habit_widget_mode') ?? 0;

      await HomeWidgetService.syncSingleHabit(
        habit,
        viewMode: viewMode,
        isDark: isDark,
      );

      final active = habits.where((h) => !h.archived).toList();
      await HomeWidgetService.syncHabits(active, isDark: isDark);
    } catch (e) {
      debugPrint('Widget toggle error: $e');
    }
  }
}

/// Syncs selected habits (up to 4) to the native Android home screen widget
/// using `home_widget`, styled for both Dark and Light modes.
class HomeWidgetService {
  HomeWidgetService._();

  static const String _androidProviderName = 'HabitWidgetProvider';
  static const String _singleProviderName = 'SingleHabitWidgetProvider';
  static const String _imageKey = 'habit_widget_image';
  static const String _singleImageKey = 'single_habit_widget_image';
  static const String _isDarkKey = 'habit_widget_is_dark';
  static const String _titleKey = 'habit_widget_title';
  static const String _subtitleKey = 'habit_widget_subtitle';
  static const String _singleTitleKey = 'single_habit_widget_title';
  static const String _singleSubtitleKey = 'single_habit_widget_subtitle';
  static const String _singleIdKey = 'single_habit_widget_id';
  static const String _singleModeKey = 'single_habit_widget_mode';

  static Future<void> syncSingleHabit(
    Habit? habit, {
    int viewMode = 0, // 0 = Heatmap, 1 = 5-Day, 2 = Monthly
    bool isDark = true,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await HomeWidget.saveWidgetData<bool>(_isDarkKey, isDark);
      await HomeWidget.saveWidgetData<String>(_singleIdKey, habit?.id ?? '');
      await HomeWidget.saveWidgetData<int>(_singleModeKey, viewMode);
      await HomeWidget.saveWidgetData<String>(
        _singleTitleKey,
        habit?.name ?? 'Habitkit',
      );
      await HomeWidget.saveWidgetData<String>(
        _singleSubtitleKey,
        habit == null
            ? 'Choose a habit in Settings'
            : (viewMode == 0
                ? 'Heatmap View'
                : (viewMode == 1 ? '5-Day View' : 'Monthly View')),
      );

      final logicalSize = viewMode == 0
          ? const Size(320, 150)
          : (viewMode == 1 ? const Size(260, 110) : const Size(210, 190));

      final widgetView = SingleHabitWidgetView(
        habit: habit,
        viewMode: viewMode,
        isDark: isDark,
      );

      await HomeWidget.renderFlutterWidget(
        widgetView,
        key: _singleImageKey,
        logicalSize: logicalSize,
        pixelRatio: 2.5,
      );

      await HomeWidget.updateWidget(androidName: _singleProviderName);
    } catch (e) {
      debugPrint('SingleHabitWidget sync skipped: $e');
    }
  }

  static Future<void> syncHabits(
    List<Habit> selectedHabits, {
    bool isDark = true,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      final displayed = selectedHabits.take(4).toList();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final doneToday = displayed
          .where((h) => h.getEntry(today).status == HabitStatus.done)
          .length;

      await HomeWidget.saveWidgetData<bool>(_isDarkKey, isDark);
      await HomeWidget.saveWidgetData<String>(_titleKey, 'Habitkit');
      await HomeWidget.saveWidgetData<String>(
        _subtitleKey,
        '$doneToday/4 today',
      );

      final widgetView = HabitSummaryWidgetView(
        habits: displayed,
        today: today,
        doneToday: doneToday,
        isDark: isDark,
      );

      await HomeWidget.renderFlutterWidget(
        widgetView,
        key: _imageKey,
        logicalSize: const Size(340, 170),
        pixelRatio: 2.5,
      );

      await HomeWidget.updateWidget(androidName: _androidProviderName);
    } catch (e) {
      debugPrint('HomeWidget sync skipped: $e');
    }
  }
}

/// Reusable widget preview card — also used inside Widget Settings Screen!
class HabitSummaryWidgetView extends StatelessWidget {
  final List<Habit> habits;
  final DateTime today;
  final int doneToday;
  final bool isDark;

  const HabitSummaryWidgetView({
    super.key,
    required this.habits,
    required this.today,
    required this.doneToday,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final dates = List.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final bgColor = isDark ? const Color(0xFF141416) : Colors.white;
    final titleColor = isDark ? Colors.white : Colors.black;
    final accentColor = isDark ? const Color(0xFF9B98FF) : AppTheme.purple;
    final mutedColor =
        isDark ? const Color(0xFF6e6e73) : const Color(0xFF777777);
    final todayBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : Colors.black;

    return Material(
      color: bgColor,
      child: Container(
        width: 340,
        height: 170,
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: isDark
              ? null
              : Border.all(color: Colors.black, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                    children: [
                      TextSpan(
                        text: 'Habit',
                        style: TextStyle(color: titleColor),
                      ),
                      TextSpan(
                        text: 'kit',
                        style: TextStyle(color: accentColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isDark ? 0.16 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: isDark
                        ? null
                        : Border.all(color: accentColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '$doneToday/4 today',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  children: dates.map((d) {
                    final isToday = d.year == today.year &&
                        d.month == today.month &&
                        d.day == today.day;
                    return Container(
                      width: 15,
                      margin: const EdgeInsets.only(left: 3),
                      alignment: Alignment.center,
                      child: Text(
                        dayLetters[d.weekday - 1],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday ? titleColor : mutedColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (habits.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'Select habits in Settings → Widget',
                    style: TextStyle(
                      fontSize: 12,
                      color: mutedColor,
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: habits.take(4).map((habit) {
                    final color = TailwindColors.getBaseColor(
                      habit.colorName,
                      isDark: isDark,
                    );
                    return Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: isDark ? 0.18 : 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: isDark
                                ? null
                                : Border.all(color: Colors.black, width: 1),
                          ),
                          child: Icon(
                            habit.iconData == LucideIcons.zap300
                                ? LucideIcons.zap300
                                : habit.iconData,
                            size: 12,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ),
                        Row(
                          children: dates.map((d) {
                            final isDone =
                                habit.getEntry(d).status == HabitStatus.done;
                            final isToday = d.year == today.year &&
                                d.month == today.month &&
                                d.day == today.day;
                            return Container(
                              width: 15,
                              height: 15,
                              margin: const EdgeInsets.only(left: 3),
                              decoration: BoxDecoration(
                                color: isDone
                                    ? color
                                    : (isDark
                                        ? color.withAlpha(28)
                                        : color.withAlpha(32)),
                                borderRadius: BorderRadius.circular(4),
                                border: isToday
                                    ? Border.all(
                                        color: todayBorderColor,
                                        width: isDark ? 1.0 : 1.4,
                                      )
                                    : (!isDark
                                        ? Border.all(
                                            color: Colors.black.withValues(alpha: 0.2),
                                            width: 0.7,
                                          )
                                        : null),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Resizable single-habit widget supporting all 3 Habitkit views:
/// - `0`: Full Heatmap
/// - `1`: 5-Day Week
/// - `2`: Monthly Column Grid
class SingleHabitWidgetView extends StatelessWidget {
  final Habit? habit;
  final int viewMode;
  final bool isDark;

  const SingleHabitWidgetView({
    super.key,
    required this.habit,
    required this.viewMode,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF141416) : Colors.white;
    final titleColor = isDark ? Colors.white : Colors.black;
    final mutedColor =
        isDark ? const Color(0xFF8e8e93) : const Color(0xFF666666);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final size = viewMode == 0
        ? const Size(320, 150)
        : (viewMode == 1 ? const Size(260, 110) : const Size(210, 190));

    if (habit == null) {
      return Material(
        color: bgColor,
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: isDark ? null : Border.all(color: Colors.black, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            'Select a habit in Settings',
            style: TextStyle(fontSize: 12, color: mutedColor),
          ),
        ),
      );
    }

    final h = habit!;
    final color = TailwindColors.getBaseColor(h.colorName, isDark: isDark);
    final isDoneToday = h.getEntry(today).status == HabitStatus.done;

    return Material(
      color: bgColor,
      child: Container(
        width: size.width,
        height: size.height,
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
        decoration: BoxDecoration(
          color: bgColor,
          gradient: isDark
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(const Color(0xFF151517), color, 0.14)!,
                    const Color(0xFF141416),
                  ],
                  stops: const [0.0, 0.55],
                )
              : null,
          borderRadius: BorderRadius.circular(20),
          border: isDark ? null : Border.all(color: Colors.black, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.18 : 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: isDark
                        ? null
                        : Border.all(color: Colors.black, width: 1),
                  ),
                  child: Icon(h.iconData, size: 15, color: color),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        h.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                          height: 1.15,
                        ),
                      ),
                      if (viewMode == 2)
                        Text(
                          _monthYear(today),
                          style: TextStyle(
                            fontSize: 10,
                            color: mutedColor,
                          ),
                        )
                      else if (h.description.isNotEmpty)
                        Text(
                          h.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: mutedColor,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDoneToday
                        ? color
                        : (isDark
                            ? const Color(0xFF1f1f22)
                            : const Color(0xFFF0F0F0)),
                    borderRadius: BorderRadius.circular(8),
                    border: isDoneToday
                        ? null
                        : Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : Colors.black,
                            width: 1,
                          ),
                  ),
                  child: Icon(
                    LucideIcons.check300,
                    size: 14,
                    color: isDoneToday
                        ? (isDark ? const Color(0xFF111113) : Colors.white)
                        : mutedColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: viewMode == 0
                  ? _buildHeatmapBody(h, color, today, isDark)
                  : (viewMode == 1
                      ? _buildFiveDayBody(h, color, today, isDark, titleColor, mutedColor)
                      : _buildMonthlyBody(h, color, today, isDark)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmapBody(
    Habit h,
    Color color,
    DateTime today,
    bool isDark,
  ) {
    const int numWeeks = 21;
    final dayOfWeek = today.weekday;
    final currentWeekStart = today.subtract(Duration(days: dayOfWeek - 1));
    final weeks = List.generate(numWeeks, (wIdx) {
      final offset = numWeeks - 1 - wIdx;
      final ws = currentWeekStart.subtract(Duration(days: offset * 7));
      return List.generate(7, (d) => ws.add(Duration(days: d)));
    });

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weeks.map((week) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: week.map((date) {
            final isFuture = date.isAfter(today);
            final isToday = date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;
            final isDone = h.getEntry(date).status == HabitStatus.done;

            final Color c;
            if (isDone) {
              c = color;
            } else if (isFuture) {
              c = isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : const Color(0xFFEAEAEA);
            } else {
              c = color.withAlpha(isDark ? 26 : 34);
            }

            return Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(3),
                border: isToday
                    ? Border.all(
                        color: isDark ? Colors.white : Colors.black,
                        width: 1.1,
                      )
                    : null,
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _buildFiveDayBody(
    Habit h,
    Color color,
    DateTime today,
    bool isDark,
    Color titleColor,
    Color mutedColor,
  ) {
    const dayShort = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    final days = List.generate(5, (i) => today.subtract(Duration(days: 4 - i)));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: days.map((date) {
        final isToday = date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;
        final isDone = h.getEntry(date).status == HabitStatus.done;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              dayShort[date.weekday - 1],
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: isToday ? titleColor : mutedColor,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 38,
              height: 28,
              decoration: BoxDecoration(
                color: isDone ? color : color.withAlpha(isDark ? 28 : 34),
                borderRadius: BorderRadius.circular(8),
                border: isToday
                    ? Border.all(
                        color: isDark ? Colors.white : Colors.black,
                        width: 1.5,
                      )
                    : (!isDark
                        ? Border.all(color: Colors.black.withValues(alpha: 0.25))
                        : null),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMonthlyBody(
    Habit h,
    Color color,
    DateTime today,
    bool isDark,
  ) {
    final first = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final leading = first.weekday - 1;
    final rows = ((leading + daysInMonth) / 7).ceil();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(rows, (r) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (c) {
            final dayNum = r * 7 + c - leading + 1;
            if (dayNum < 1 || dayNum > daysInMonth) {
              return const SizedBox(width: 19, height: 19);
            }
            final date = DateTime(today.year, today.month, dayNum);
            final isToday = dayNum == today.day;
            final isFuture = date.isAfter(today);
            final isDone = h.getEntry(date).status == HabitStatus.done;

            return Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: isDone
                    ? color
                    : (isFuture
                        ? (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : const Color(0xFFEAEAEA))
                        : color.withAlpha(isDark ? 26 : 34)),
                borderRadius: BorderRadius.circular(5),
                border: isToday
                    ? Border.all(
                        color: isDark ? Colors.white : Colors.black,
                        width: 1.3,
                      )
                    : null,
              ),
            );
          }),
        );
      }),
    );
  }

  String _monthYear(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}
