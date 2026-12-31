import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import '../services/home_widget_service.dart';

/// Core state management provider for the HabitKit app.
/// Handles loading/saving data, filtering habits, managing user settings,
/// and computing statistics like streaks and completion ratios.
class HabitProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  Set<String> _activeFilters = {};
  int _viewMode = 1; // 0 = grid, 1 = detailed (heatmap), 2 = compact
  ThemeMode _themeMode = ThemeMode.light;

  // General settings
  bool _weekStartsSunday = false;
  bool _highlightCurrentDay = true;
  bool _allowCrashlytics = false;
  bool _showViewModeBar = true;
  bool _showCategoryFilter = true;
  bool _legacyPerformanceMode = true;
  bool _notesAutocomplete = true;
  List<String> _widgetHabitIds = [];
  String? _singleWidgetHabitId;
  int _singleWidgetViewMode = 0; // 0 = Heatmap, 1 = 5-Day, 2 = Monthly

  /// Returns a list of active (unarchived) habits.
  List<Habit> get habits =>
      _habits.where((h) => !h.archived).toList();

  List<Habit> get archivedHabits =>
      _habits.where((h) => h.archived).toList();

  /// Returns a list of habits that are actively filtered by category.
  /// If no filters are active, it returns all active habits.
  List<Habit> get filteredHabits {
    final active = habits;
    if (_activeFilters.isEmpty) return active;
    return active.where((h) => h.categories.any((c) => _activeFilters.contains(c))).toList();
  }

  Set<String> get activeFilters => _activeFilters;
  int get viewMode => _viewMode;
  ThemeMode get themeMode => _themeMode;

  // General settings getters
  bool get weekStartsSunday => _weekStartsSunday;
  bool get highlightCurrentDay => _highlightCurrentDay;
  bool get allowCrashlytics => _allowCrashlytics;
  bool get showViewModeBar => _showViewModeBar;
  bool get showCategoryFilter => _showCategoryFilter;
  bool get legacyPerformanceMode => _legacyPerformanceMode;
  bool get notesAutocomplete => _notesAutocomplete;
  List<String> get widgetHabitIds => List.unmodifiable(_widgetHabitIds);
  String? get singleWidgetHabitId => _singleWidgetHabitId;
  int get singleWidgetViewMode => _singleWidgetViewMode;

  void setSingleWidgetHabitId(String? habitId) {
    _singleWidgetHabitId = habitId;
    _notifyAndSaveSettings();
    syncHomeWidget();
  }

  void setSingleWidgetViewMode(int mode) {
    _singleWidgetViewMode = mode;
    _notifyAndSaveSettings();
    syncHomeWidget();
  }

  void toggleWidgetHabit(String habitId) {
    if (_widgetHabitIds.contains(habitId)) {
      _widgetHabitIds.remove(habitId);
    } else if (_widgetHabitIds.length < 4) {
      _widgetHabitIds.add(habitId);
    }
    _notifyAndSaveSettings();
    syncHomeWidget();
  }

  void setWidgetHabitIds(List<String> ids) {
    _widgetHabitIds = ids.take(4).toList();
    _notifyAndSaveSettings();
    syncHomeWidget();
  }

  Future<void> _syncWidgets() async {
    final active = habits;
    final selected = _widgetHabitIds.isNotEmpty
        ? _widgetHabitIds
            .map((id) {
              final m = active.where((h) => h.id == id);
              return m.isNotEmpty ? m.first : null;
            })
            .whereType<Habit>()
            .take(4)
            .toList()
        : active.take(4).toList();
    final isDark = _themeMode == ThemeMode.dark;
    HomeWidgetService.gradient = _gradient;
    await HomeWidgetService.syncList(active, isDark: isDark);
    await HomeWidgetService.syncHabits(selected, isDark: isDark);

    Habit? singleHabit;
    if (_singleWidgetHabitId != null) {
      final m = active.where((h) => h.id == _singleWidgetHabitId);
      if (m.isNotEmpty) singleHabit = m.first;
    }
    singleHabit ??= active.isNotEmpty ? active.first : null;
    await HomeWidgetService.syncSingleHabit(
      singleHabit,
      viewMode: _singleWidgetViewMode,
      isDark: isDark,
    );
  }

  /// Initializes the provider by loading habits and settings from local storage.
  HabitProvider() {
    ready = _loadData();
  }

  /// Completes once the first load has finished.
  late final Future<void> ready;

  /// Reloads habits written outside this isolate (home screen widgets).
  Future<void> reload() async {
    _habits = await DatabaseService.instance.getAllHabits();
    notifyListeners();
    syncHomeWidget();
  }

  bool _gradient = true;
  bool get gradientEnabled => _gradient;

  /// Tint amount for dark gradients; zero gives a flat colour.
  double tint(double amount) => _gradient ? amount : 0;

  void setGradientEnabled(bool value) {
    _gradient = value;
    _notifyAndSaveSettings();
    syncHomeWidget();
  }

  Timer? _syncTimer;

  /// Debounced so rapid changes don't render the same widget images at once.
  void syncHomeWidget() {
    _syncTimer?.cancel();
    _syncTimer = Timer(const Duration(milliseconds: 400), _syncWidgets);
  }

  /// Loads habits from SQLite and settings from [SharedPreferences].
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    try {
      _habits = await DatabaseService.instance.getAllHabits();
      
      // Migration from SharedPreferences to SQLite (only once)
      if (_habits.isEmpty) {
        final data = prefs.getString('habits_data');
        if (data != null) {
          final List<dynamic> decoded = jsonDecode(data);
          _habits = decoded.map((e) => Habit.fromJson(e)).toList();
          await DatabaseService.instance.replaceAllHabits(_habits);
        }
      }
    } catch (e) {
      debugPrint('Database load error: $e');
      _habits = [];
    }
    
    _gradient = prefs.getBool('enable_gradient') ?? true;
    _activeFilters = (prefs.getStringList('activeFilters') ?? []).toSet();
    _viewMode = prefs.getInt('view_mode') ?? 1;
    final themeIndex = prefs.getInt('theme_mode') ?? ThemeMode.light.index;
    _themeMode = ThemeMode.values.firstWhere((e) => e.index == themeIndex, orElse: () => ThemeMode.light);
    
    // Load general settings
    _weekStartsSunday = prefs.getBool('week_starts_sunday') ?? false;
    _highlightCurrentDay = prefs.getBool('highlight_current_day') ?? true;
    _allowCrashlytics = prefs.getBool('allow_crashlytics') ?? false;
    _showViewModeBar = prefs.getBool('show_view_mode_bar') ?? true;
    _showCategoryFilter = prefs.getBool('show_category_filter') ?? true;
    _legacyPerformanceMode = prefs.getBool('legacy_performance_mode') ?? true;
    _notesAutocomplete = prefs.getBool('notes_autocomplete') ?? true;
    _widgetHabitIds = prefs.getStringList('widget_habit_ids') ?? [];
    _singleWidgetHabitId = prefs.getString('single_widget_habit_id');
    _singleWidgetViewMode = prefs.getInt('single_widget_view_mode') ?? 0;

    notifyListeners();
    syncHomeWidget();
  }

  /// Saves general settings to local storage.
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('activeFilters', _activeFilters.toList());
    await prefs.setBool('enable_gradient', _gradient);
    await prefs.setInt('view_mode', _viewMode);
    await prefs.setInt('theme_mode', _themeMode.index);

    // Save general settings
    await prefs.setBool('week_starts_sunday', _weekStartsSunday);
    await prefs.setBool('highlight_current_day', _highlightCurrentDay);
    await prefs.setBool('allow_crashlytics', _allowCrashlytics);
    await prefs.setBool('show_view_mode_bar', _showViewModeBar);
    await prefs.setBool('show_category_filter', _showCategoryFilter);
    await prefs.setBool('legacy_performance_mode', _legacyPerformanceMode);
    await prefs.setBool('notes_autocomplete', _notesAutocomplete);
    await prefs.setStringList('widget_habit_ids', _widgetHabitIds);
    if (_singleWidgetHabitId != null) {
      await prefs.setString('single_widget_habit_id', _singleWidgetHabitId!);
    } else {
      await prefs.remove('single_widget_habit_id');
    }
    await prefs.setInt('single_widget_view_mode', _singleWidgetViewMode);
  }

  void setNotesAutocomplete(bool value) {
    _notesAutocomplete = value;
    _notifyAndSaveSettings();
  }

  void _notifyAndSaveSettings() {
    notifyListeners();
    _saveSettings();
  }

  /// Toggles a category filter on or off, updating the active filters list.
  void toggleFilter(String category) {
    if (_activeFilters.contains(category)) {
      _activeFilters.remove(category);
    } else {
      _activeFilters.add(category);
    }
    _notifyAndSaveSettings();
  }

  void setViewMode(int mode) {
    _viewMode = mode;
    _notifyAndSaveSettings();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _saveSettings();
    notifyListeners();
    syncHomeWidget();
  }

  // General settings setters
  void setWeekStartsSunday(bool value) {
    _weekStartsSunday = value;
    _notifyAndSaveSettings();
  }

  void setHighlightCurrentDay(bool value) {
    _highlightCurrentDay = value;
    _notifyAndSaveSettings();
  }

  void setAllowCrashlytics(bool value) {
    _allowCrashlytics = value;
    _notifyAndSaveSettings();
  }

  void setShowViewModeBar(bool value) {
    _showViewModeBar = value;
    _notifyAndSaveSettings();
  }

  void setShowCategoryFilter(bool value) {
    _showCategoryFilter = value;
    _notifyAndSaveSettings();
  }

  void setLegacyPerformanceMode(bool value) {
    _legacyPerformanceMode = value;
    _notifyAndSaveSettings();
  }

  /// Toggles the completion status of a habit for today.
  void toggleTodayCompletion(String habitId) {
    toggleCompletionForDate(habitId, DateTime.now());
  }

  /// Toggles the completion status of a habit for a specific [date].
  void toggleCompletionForDate(String habitId, DateTime date) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final entry = habit.getEntry(date);
    
    int newCompletions = entry.currentCompletions + 1;
    HabitStatus newStatus = HabitStatus.empty;
    
    if (newCompletions >= habit.goalCount) {
      newStatus = HabitStatus.done;
      newCompletions = habit.goalCount;
    }
    
    if (entry.status == HabitStatus.done) {
      newCompletions = 0;
      newStatus = HabitStatus.empty;
    }

    final newEntry = HabitEntry(
      status: newStatus,
      note: entry.note,
      currentCompletions: newCompletions,
    );

    habit.setEntry(date, newEntry);
    DatabaseService.instance.insertEntry(habitId, habit.dateKey(date), newEntry);
    notifyListeners();
    syncHomeWidget();
  }

  /// Directly sets the status of a habit for a specific date, maintaining existing notes.
  void setDayStatus(String habitId, DateTime date, HabitStatus status) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final entry = habit.getEntry(date);
    final newEntry = HabitEntry(status: status, note: entry.note, currentCompletions: entry.currentCompletions);
    habit.setEntry(date, newEntry);
    DatabaseService.instance.insertEntry(habitId, habit.dateKey(date), newEntry);
    notifyListeners();
    syncHomeWidget();
  }

  void setDayNote(String habitId, DateTime date, String? note) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final entry = habit.getEntry(date);
    final newEntry = HabitEntry(status: entry.status, note: note, currentCompletions: entry.currentCompletions);
    habit.setEntry(date, newEntry);
    DatabaseService.instance.insertEntry(habitId, habit.dateKey(date), newEntry);
    notifyListeners();
    syncHomeWidget();
  }

  /// Appends an activity summary to the existing note for a given date.
  /// This is additive — it never overwrites the user's existing reflection text.
  /// A "---" separator is inserted between existing content and the new summary.
  void appendActivityNote(String habitId, DateTime date, String activitySummary) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final entry = habit.getEntry(date);
    final existingNote = entry.note ?? '';
    // If there's already text, separate with a visual divider
    final separator = existingNote.isNotEmpty ? '\n---\n' : '';
    final combinedNote = '$existingNote$separator$activitySummary';
    final newEntry = HabitEntry(
      status: entry.status,
      note: combinedNote,
      currentCompletions: entry.currentCompletions,
    );
    habit.setEntry(date, newEntry);
    DatabaseService.instance.insertEntry(habitId, habit.dateKey(date), newEntry);
    notifyListeners();
    syncHomeWidget();
  }

  /// Marks a habit as complete for a specific date via activity import.
  /// Unlike toggleCompletionForDate, this always sets done + full goal count.
  /// It never toggles back to empty — the user must do that manually.
  /// Existing notes are preserved.
  void markCompleteForActivityImport(String habitId, DateTime date) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final entry = habit.getEntry(date);
    final newEntry = HabitEntry(
      status: HabitStatus.done,
      note: entry.note,
      currentCompletions: habit.goalCount,
    );
    habit.setEntry(date, newEntry);
    DatabaseService.instance.insertEntry(habitId, habit.dateKey(date), newEntry);
    notifyListeners();
    syncHomeWidget();
  }

  /// Adds a new habit to the start of the list and schedules reminders.
  void addHabit(Habit habit) {
    _habits.insert(0, habit);
    DatabaseService.instance.insertHabit(habit);
    NotificationService().scheduleHabitReminders(habit);
    notifyListeners();
    syncHomeWidget();
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      DatabaseService.instance.updateHabit(habit);
      NotificationService().scheduleHabitReminders(habit);
      notifyListeners();
      syncHomeWidget();
    }
  }

  /// Exports all habit data to a JSON encoded string for backup purposes.
  String exportData() {
    return jsonEncode(_habits.map((h) => h.toJson()).toList());
  }

  /// Imports habit data from a JSON string.
  Future<void> importData(String jsonString) async {
    try {
      final dynamic decoded = jsonDecode(jsonString);
      
      if (decoded is List) {
        _habits = decoded.map((e) => Habit.fromJson(e)).toList();
      } else if (decoded is Map<String, dynamic>) {
        final List<dynamic> habitsData = decoded['habits'] ?? [];
        final List<dynamic> completionsData = decoded['completions'] ?? [];
        final List<dynamic> intervalsData = decoded['intervals'] ?? [];
        final List<dynamic> remindersData = decoded['reminders'] ?? [];
        final List<dynamic> categoriesData = decoded['categories'] is List
            ? decoded['categories']
            : [];
        final List<dynamic> habitCategoriesJoin =
            decoded['habitCategories'] is List
                ? decoded['habitCategories']
                : (decoded['categoryHabits'] is List
                    ? decoded['categoryHabits']
                    : []);

        // Build category ID -> normalized name lookup
        final Map<String, String> categoryNameById = {};
        for (final c in categoriesData) {
          if (c is Map) {
            final cid = c['id']?.toString();
            final cname = (c['name'] ?? c['title'] ?? c['label'])?.toString().trim().toLowerCase();
            if (cid != null && cname != null && cname.isNotEmpty) {
              categoryNameById[cid] = cname;
            }
          }
        }

        // Build habitId -> categories from join table if present
        final Map<String, Set<String>> joinCategoriesByHabit = {};
        for (final jc in habitCategoriesJoin) {
          if (jc is Map) {
            final hid = jc['habitId']?.toString();
            final cid = jc['categoryId']?.toString();
            if (hid != null && cid != null) {
              final resolved = categoryNameById[cid] ?? cid.trim().toLowerCase();
              if (resolved.isNotEmpty) {
                joinCategoriesByHabit.putIfAbsent(hid, () => <String>{}).add(resolved);
              }
            }
          }
        }

        Set<String> extractCategories(Map<dynamic, dynamic> hData) {
          final result = <String>{};
          void addVal(dynamic v) {
            if (v == null) return;
            if (v is Map) {
              final raw = (v['name'] ?? v['title'] ?? v['label'] ?? v['id'])?.toString().trim().toLowerCase();
              if (raw != null && raw.isNotEmpty) {
                result.add(categoryNameById[raw] ?? raw);
              }
              return;
            }
            final s = v.toString().trim();
            if (s.isEmpty) return;
            // Check lookup by exact ID first, then lowercase
            final resolved = categoryNameById[s] ?? categoryNameById[s.toLowerCase()];
            if (resolved != null && resolved.isNotEmpty) {
              result.add(resolved);
            } else if (v is int && categoriesData.isNotEmpty && v >= 0 && v < categoriesData.length) {
              final item = categoriesData[v];
              if (item is Map) {
                final cname = (item['name'] ?? item['title'])?.toString().trim().toLowerCase();
                if (cname != null && cname.isNotEmpty) result.add(cname);
              } else {
                result.add(item.toString().trim().toLowerCase());
              }
            } else {
              result.add(s.toLowerCase());
            }
          }

          if (hData['categories'] is List) {
            for (final v in hData['categories']) {
              addVal(v);
            }
          }
          if (hData['categoryIds'] is List) {
            for (final v in hData['categoryIds']) {
              addVal(v);
            }
          }
          if (hData['category_ids'] is List) {
            for (final v in hData['category_ids']) {
              addVal(v);
            }
          }
          if (hData['category'] != null) {
            addVal(hData['category']);
          }
          if (hData['categoryId'] != null) {
            addVal(hData['categoryId']);
          }
          final hid = hData['id']?.toString();
          if (hid != null && joinCategoriesByHabit.containsKey(hid)) {
            result.addAll(joinCategoriesByHabit[hid]!);
          }
          return result;
        }
        
        IconData parseIconName(String name) {
          switch (name) {
            case 'activity': return LucideIcons.activity300;
            case 'bar_chart': return LucideIcons.barChart300;
            case 'hiking': return LucideIcons.mountain300;
            case 'book': return LucideIcons.book300;
            case 'treadmill': return LucideIcons.footprints300;
            case 'terminal': return LucideIcons.terminal300;
            case 'cup_soda': return LucideIcons.glassWater300;
            case 'gamepad': return LucideIcons.gamepad300;
            case 'beer': return LucideIcons.beer300;
            case 'calendar': return LucideIcons.calendar300;
            case 'yoga': return LucideIcons.smile300;
            case 'dumbbell': return LucideIcons.dumbbell300;
            case 'rocket': return LucideIcons.rocket300;
            case 'chess': return LucideIcons.dice5300;
            case 'glass': return LucideIcons.glassWater300;
            default: return LucideIcons.star300;
          }
        }

        List<Habit> parsedHabits = [];
        for (var hData in habitsData) {
          Color color = AppTheme.habitColors[0];
          String colorName = 'blue';
          if (hData['color'] is String) {
            colorName = hData['color'];
            color = TailwindColors.nameToColor(colorName);
          } else if (hData['color'] is int) {
            color = Color(hData['color']);
            colorName = hData['colorName'] ?? TailwindColors.colorToName(color, isDark: false);
          }

          IconData iconData = AppTheme.habitIcons[0];
          if (hData['icon'] is String) {
            iconData = parseIconName(hData['icon']);
          } else if (hData['iconData'] != null) {
            iconData = IconData(
              hData['iconData'],
              fontFamily: hData['fontFamily'] ?? 'MaterialIcons',
              fontPackage: hData['fontPackage'],
            );
          }

          int goalCount = hData['goalCount'] ?? hData['completionsPerDay'] ?? 1;
          HabitInterval interval = HabitInterval.daily;
          for (var iData in intervalsData) {
            if (iData['habitId'] == hData['id']) {
              goalCount = iData['requiredNumberOfCompletionsPerDay'] ?? iData['requiredNumberOfCompletions'] ?? goalCount;
              switch ((iData['type'] ?? 'day').toString().toLowerCase()) {
                case 'week':
                  interval = HabitInterval.weekly;
                  break;
                case 'month':
                  interval = HabitInterval.monthly;
                  break;
                case 'none':
                  interval = HabitInterval.none;
                  break;
                default:
                  interval = HabitInterval.daily;
              }
              break;
            }
          }

          // Smart fallback category assignment when HabitKit export JSON contains no category field
          Set<String> resolvedCategories = extractCategories(hData);
          if (resolvedCategories.isEmpty) {
            final text = '${hData['name'] ?? ''} ${hData['description'] ?? ''} ${hData['icon'] ?? ''}'.toLowerCase();
            if (RegExp(r'gym|walk|weight|protein|loose|run|fitness|workout|dumbbell|treadmill|yoga').hasMatch(text)) {
              resolvedCategories.add('fitness');
            } else if (RegExp(r'chapter|wpme|article|dsa|leetcode|pyq|apti|semi|study|book|read|prep').hasMatch(text)) {
              resolvedCategories.add('study');
            } else if (RegExp(r'code|coding|dev|project|terminal|work|roadmap').hasMatch(text)) {
              resolvedCategories.add('work');
            } else if (RegExp(r'hydrat|water|health|apple|sleep|peace|journal|beer|glass|cup_soda').hasMatch(text)) {
              resolvedCategories.add('health');
            } else if (RegExp(r'goal|discipline|gold|habit|chess').hasMatch(text)) {
              resolvedCategories.add('discipline');
            }
          }

          Set<int>? reminderDays;
          TimeOfDay? reminderTime;
          for (var rData in remindersData) {
            if (rData['habitId'] == hData['id']) {
              if (rData['weekdayIndices'] != null) {
                reminderDays = Set<int>.from(rData['weekdayIndices']);
              }
              if (rData['hour'] != null && rData['minute'] != null) {
                reminderTime = TimeOfDay(hour: rData['hour'] as int, minute: rData['minute'] as int);
              }
              break;
            }
          }

          final habit = Habit(
            id: hData['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
            name: hData['name'] ?? 'Unknown',
            description: hData['description'] ?? '',
            color: color,
            colorName: colorName,
            iconData: iconData, 
            categories: resolvedCategories,
            interval: interval,
            goalCount: goalCount,
            archived: hData['archived'] == true,
            isInverse: hData['isInverse'] == true,
            reminderDays: reminderDays,
            reminderTime: reminderTime,
            createdAt: hData['createdAt'] != null ? DateTime.tryParse(hData['createdAt']) ?? DateTime.now() : DateTime.now(),
            orderIndex: hData['orderIndex'] ?? 0,
          );
          
          for (var cData in completionsData) {
            if (cData['habitId'] == habit.id) {
              final dateStr = cData['date'];
              if (dateStr != null) {
                final date = DateTime.tryParse(dateStr)?.toLocal();
                if (date != null) {
                  final amount = cData['amountOfCompletions'] ?? 1;
                  HabitStatus status = HabitStatus.done;
                  if (cData.containsKey('amountOfCompletions') && amount == 0) {
                     status = HabitStatus.missed;
                  } else if (amount > 0 && amount < habit.goalCount) {
                     status = HabitStatus.empty;
                  }
                  habit.setEntry(date, HabitEntry(
                    status: status, 
                    currentCompletions: amount,
                  ));
                }
              }
            }
          }
          parsedHabits.add(habit);
        }
        _habits = parsedHabits;
      }
      
      // Clear DB and write new state in one fast SQLite transaction/batch
      await DatabaseService.instance.replaceAllHabits(_habits);
      
      // Clear stale filters if none of the imported habits match them
      final availableCats = _habits.expand((h) => h.categories).toSet();
      _activeFilters.removeWhere((f) => !availableCats.contains(f));
      await _saveSettings();

      notifyListeners();
    } catch (e) {
      debugPrint('Import failed: $e');
      throw Exception('Invalid JSON data format');
    }
  }

  void archiveHabit(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    habit.archived = true;
    DatabaseService.instance.updateHabit(habit);
    NotificationService().cancelHabitReminders(habit.id);
    notifyListeners();
    syncHomeWidget();
  }

  void restoreHabit(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    habit.archived = false;
    DatabaseService.instance.updateHabit(habit);
    NotificationService().scheduleHabitReminders(habit);
    notifyListeners();
    syncHomeWidget();
  }

  void deleteHabitPermanently(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    DatabaseService.instance.deleteHabit(habitId);
    NotificationService().cancelHabitReminders(habitId);
    notifyListeners();
    syncHomeWidget();
  }

  void reorderHabits(int oldIndex, int newIndex) {
    final activeList = habits;
    if (newIndex > oldIndex) newIndex--;
    final item = activeList.removeAt(oldIndex);
    activeList.insert(newIndex, item);

    // Rebuild the full list preserving archived habits order
    final archived = archivedHabits;
    _habits = [...activeList, ...archived];
    
    // Update order index in DB
    for (int i = 0; i < _habits.length; i++) {
      _habits[i].orderIndex = i;
      DatabaseService.instance.updateHabit(_habits[i]);
    }
    
    notifyListeners();
    syncHomeWidget();
  }

  // Stats calculations
  /// Calculates the total number of completions across all habits, or for a specific [habitId].
  int getTotalCompletions({String? habitId}) {
    int count = 0;
    final targetHabits =
        habitId != null ? [_habits.firstWhere((h) => h.id == habitId)] : habits;
    for (final habit in targetHabits) {
      for (final entry in habit.entries.values) {
        if (entry.status == HabitStatus.done) count++;
      }
    }
    return count;
  }

  /// Calculates the current continuous streak of completions counting backwards from today.
  int getCurrentStreak({String? habitId}) {
    final now = DateTime.now();
    int streak = 0;
    final targetHabits =
        habitId != null ? [_habits.firstWhere((h) => h.id == habitId)] : habits;

    for (int i = 0; i <= 365; i++) {
      final date = now.subtract(Duration(days: i));
      final allDone =
          targetHabits.every((h) => h.getEntry(date).status == HabitStatus.done);
      if (allDone) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int getBestStreak({String? habitId}) {
    final now = DateTime.now();
    int best = 0;
    int current = 0;
    final targetHabits =
        habitId != null ? [_habits.firstWhere((h) => h.id == habitId)] : habits;

    for (int i = 365; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final allDone =
          targetHabits.every((h) => h.getEntry(date).status == HabitStatus.done);
      if (allDone) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  List<double> getMonthlyData(int year, {String? habitId}) {
    List<double> monthlyCompletions = List.filled(12, 0.0);
    
    if (_habits.isEmpty) return monthlyCompletions;

    final targetHabits = habitId != null 
        ? [_habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first)] 
        : habits;

    for (final habit in targetHabits) {
      for (final dateKey in habit.entries.keys) {
        final parts = dateKey.split('-');
        if (parts.length == 3) {
          final entryYear = int.tryParse(parts[0]);
          final entryMonth = int.tryParse(parts[1]);
          if (entryYear == year && entryMonth != null && entryMonth >= 1 && entryMonth <= 12) {
            final entry = habit.entries[dateKey]!;
            if (entry.status == HabitStatus.done) {
              monthlyCompletions[entryMonth - 1] += 1.0;
            } else if (entry.currentCompletions > 0 && habit.goalCount > 0) {
              monthlyCompletions[entryMonth - 1] += (entry.currentCompletions / habit.goalCount);
            }
          }
        }
      }
    }
    return monthlyCompletions;
  }

  /// Returns a map of dateKey -> completion ratio for every day in the given year.
  /// Used by the stats screen year heatmap.
  Map<String, double> getYearCompletionRatioMap(int year, {String? habitId}) {
    final Map<String, double> result = {};

    if (_habits.isEmpty) return result;

    final targetHabits = habitId != null
        ? [_habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first)]
        : habits;

    // Iterate every day of the year
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31);
    for (var date = startDate; !date.isAfter(endDate); date = date.add(const Duration(days: 1))) {
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      if (targetHabits.isEmpty) {
        result[key] = 0.0;
        continue;
      }

      double totalRatio = 0.0;
      for (final habit in targetHabits) {
        totalRatio += habit.getCompletionRatio(date);
      }
      result[key] = totalRatio / targetHabits.length;
    }

    return result;
  }

  /// Returns the habit color name to use for a specific habit in the year heatmap.
  String getHabitColorName({String? habitId}) {
    if (habitId == null) return 'purple';
    try {
      return _habits.firstWhere((h) => h.id == habitId).colorName;
    } catch (_) {
      return 'purple';
    }
  }

  /// Returns a 5-point list of hour-based completion timeline data points for the given year.
  List<double> getCompletionTimelineData(int year, {String? habitId}) {
    final targetHabits = habitId != null 
        ? [_habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first)] 
        : habits;

    if (targetHabits.isEmpty) return [7.0, 10.0, 13.0, 17.0, 21.0];

    List<double> hourPoints = [];
    for (final habit in targetHabits) {
      if (habit.reminderTime != null) {
        hourPoints.add(habit.reminderTime!.hour + (habit.reminderTime!.minute / 60.0));
      }
    }

    if (hourPoints.isEmpty) {
      return [7.0, 9.5, 12.0, 16.5, 20.0];
    }

    hourPoints.sort();
    if (hourPoints.length < 5) {
      double minH = hourPoints.first;
      double maxH = hourPoints.last;
      if ((maxH - minH).abs() < 2.0) {
        minH = (minH - 3).clamp(6.0, 20.0);
        maxH = (maxH + 3).clamp(9.0, 23.0);
      }
      final step = (maxH - minH) / 4;
      return List.generate(5, (i) => minH + (step * i));
    }

    final step = (hourPoints.length - 1) / 4;
    return List.generate(5, (i) => hourPoints[(i * step).round()]);
  }
}
