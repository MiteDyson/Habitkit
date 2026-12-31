import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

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
      // The list widget sends a date; other widgets mean today.
      final today = DateTime.tryParse(uri.queryParameters['date'] ?? '') ??
          DateTime(now.year, now.month, now.day);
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

      // Redraw every widget with the user's saved choices.
      final prefs = await SharedPreferences.getInstance();
      final isDark =
          await HomeWidget.getWidgetData<bool>('habit_widget_is_dark') ?? true;
      HomeWidgetService.gradient = prefs.getBool('enable_gradient') ?? true;
      final active = habits.where((h) => !h.archived).toList();
      await HomeWidgetService.syncList(active, isDark: isDark);

      final ids = prefs.getStringList('widget_habit_ids') ?? [];
      final chosen = [
        for (final id in ids) ...active.where((h) => h.id == id),
      ];
      await HomeWidgetService.syncHabits(chosen.isEmpty ? active : chosen,
          isDark: isDark);

      final singleId = prefs.getString('single_widget_habit_id');
      final single = active.where((h) => h.id == singleId);
      await HomeWidgetService.syncSingleHabit(
        single.isNotEmpty ? single.first : active.firstOrNull,
        viewMode: prefs.getInt('single_widget_view_mode') ?? 0,
        isDark: isDark,
      );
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
  static const String _isDarkKey = 'habit_widget_is_dark';
  static const String _singleIdKey = 'single_habit_widget_id';

  /// Mirrors the in-app gradient setting.
  static bool gradient = true;

  /// Data for the resizable 5-day list widget, which is drawn natively.
  static Future<void> syncList(List<Habit> habits, {bool isDark = true}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final rows = <Map<String, Object?>>[];
      for (final h in habits) {
        final color = TailwindColors.getBaseColor(h.colorName, isDark: isDark);
        String? icon;
        try {
          // Native widgets can't draw icon fonts, so save each icon as an image.
          icon = await HomeWidget.renderFlutterWidget(
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.18 : 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(h.iconData, size: 12, color: color),
            ),
            key: 'icon_${h.id}',
            logicalSize: const Size(22, 22),
            pixelRatio: 3,
          ) as String?;
        } catch (e) {
          debugPrint('Icon render skipped: $e');
        }
        rows.add({
          'id': h.id,
          'name': h.name,
          'icon': icon,
          'color': color.toARGB32(),
          'done': [
            for (final e in h.entries.entries)
              if (e.value.status == HabitStatus.done) e.key,
          ],
        });
      }
      await HomeWidget.saveWidgetData<bool>(_isDarkKey, isDark);
      await HomeWidget.saveWidgetData<String>('list_habits', jsonEncode(rows));
      await HomeWidget.updateWidget(androidName: 'HabitListWidgetProvider');
    } catch (e) {
      debugPrint('List widget sync skipped: $e');
    }
  }

  /// Saves the default habit; each widget draws itself natively.
  static Future<void> syncSingleHabit(
    Habit? habit, {
    int viewMode = 0, // Unused: the widget's size picks the view
    bool isDark = true,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await HomeWidget.saveWidgetData<bool>(_isDarkKey, isDark);
      await HomeWidget.saveWidgetData<String>(_singleIdKey, habit?.id ?? '');
      await HomeWidget.updateWidget(androidName: _singleProviderName);
    } catch (e) {
      debugPrint('SingleHabitWidget sync skipped: $e');
    }
  }

  /// Saves the habits picked for the 4-habit widget, which draws natively.
  static Future<void> syncHabits(
    List<Habit> selectedHabits, {
    bool isDark = true,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await HomeWidget.saveWidgetData<bool>(_isDarkKey, isDark);
      await HomeWidget.saveWidgetData<String>(
          'summary_ids', selectedHabits.take(4).map((h) => h.id).join(','));
      await HomeWidget.updateWidget(androidName: _androidProviderName);
    } catch (e) {
      debugPrint('HomeWidget sync skipped: $e');
    }
  }
}
