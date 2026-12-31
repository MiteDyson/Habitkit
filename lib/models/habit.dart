import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum HabitStatus { done, missed, empty }

enum HabitInterval { none, daily, weekly, monthly }

class HabitEntry {
  HabitStatus status;
  String? note;
  int currentCompletions;

  HabitEntry({this.status = HabitStatus.empty, this.note, this.currentCompletions = 0});

  HabitEntry copyWith({HabitStatus? status, String? note, int? currentCompletions}) {
    return HabitEntry(
      status: status ?? this.status,
      note: note ?? this.note,
      currentCompletions: currentCompletions ?? this.currentCompletions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.index,
      'note': note,
      'currentCompletions': currentCompletions,
    };
  }

  factory HabitEntry.fromJson(Map<String, dynamic> json) {
    return HabitEntry(
      status: HabitStatus.values[json['status'] ?? 2],
      note: json['note'],
      currentCompletions: json['currentCompletions'] ?? (json['status'] == 0 ? 1 : 0),
    );
  }
}

class Habit {
  final String id;
  String name;
  String description;
  IconData iconData;
  String emoji;
  Color color;
  /// Tailwind color name (e.g. "emerald", "violet") — matches original app.
  String colorName;
  Set<String> categories;
  HabitInterval interval;
  int goalCount;
  Map<String, HabitEntry> entries;
  bool archived;
  bool enableNotes;
  Set<int>? reminderDays;
  TimeOfDay? reminderTime;
  /// Whether this is an "inverse" / "avoid" habit (e.g. "Don't smoke").
  bool isInverse;
  /// Manual sort order index.
  int orderIndex;
  /// When this habit was created.
  DateTime createdAt;

  Habit({
    required this.id,
    required this.name,
    this.description = '',
    this.iconData = LucideIcons.zap300,
    this.emoji = '⚡',
    required this.color,
    String? colorName,
    this.categories = const {},
    this.interval = HabitInterval.daily,
    this.goalCount = 1,
    Map<String, HabitEntry>? entries,
    this.archived = false,
    this.enableNotes = true,
    this.reminderDays,
    this.reminderTime,
    this.isInverse = false,
    this.orderIndex = 0,
    DateTime? createdAt,
  })  : entries = entries ?? {},
        colorName = colorName ?? TailwindColors.colorToName(color, isDark: false),
        createdAt = createdAt ?? DateTime.now();

  String dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  HabitEntry getEntry(DateTime date) {
    return entries[dateKey(date)] ?? HabitEntry();
  }

  void setEntry(DateTime date, HabitEntry entry) {
    entries[dateKey(date)] = entry;
  }

  /// Returns the completion ratio [0.0, 1.0] for a given date.
  /// Used by the gradient heatmap coloring (matches CompletionHandling logic).
  double getCompletionRatio(DateTime date) {
    final entry = getEntry(date);
    if (entry.status == HabitStatus.done) return 1.0;
    if (goalCount <= 0) return 0.0;
    return (entry.currentCompletions / goalCount).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconData': iconData.codePoint,
      'fontFamily': iconData.fontFamily,
      'fontPackage': iconData.fontPackage,
      'emoji': emoji,
      'color': color.toARGB32(), // value is an int
      'colorName': colorName,
      'categories': categories.toList(),
      'interval': interval.index,
      'goalCount': goalCount,
      'archived': archived,
      'enableNotes': enableNotes,
      'entries': entries.map((key, value) => MapEntry(key, value.toJson())),
      'reminderDays': reminderDays?.toList(),
      'reminderTime': reminderTime != null ? '${reminderTime!.hour}:${reminderTime!.minute}' : null,
      'isInverse': isInverse,
      'orderIndex': orderIndex,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static IconData parseLegacyIconName(String name) {
    switch (name.toLowerCase()) {
      case 'activity': case 'run': case 'running': return LucideIcons.activity300;
      case 'bar_chart': case 'chart': return LucideIcons.barChart300;
      case 'hiking': case 'mountain': case 'walk': return LucideIcons.mountain300;
      case 'book': case 'read': case 'reading': return LucideIcons.book300;
      case 'treadmill': case 'steps': return LucideIcons.footprints300;
      case 'terminal': case 'code': case 'coding': return LucideIcons.terminal300;
      case 'cup_soda': case 'water': case 'drink': return LucideIcons.glassWater300;
      case 'gamepad': case 'game': return LucideIcons.gamepad2300;
      case 'beer': case 'alcohol': return LucideIcons.beer300;
      case 'calendar': return LucideIcons.calendar300;
      case 'yoga': case 'meditation': case 'smile': return LucideIcons.smile300;
      case 'dumbbell': case 'gym': case 'workout': return LucideIcons.dumbbell300;
      case 'rocket': return LucideIcons.rocket300;
      case 'chess': return LucideIcons.dice5300;
      case 'glass': return LucideIcons.glassWater300;
      case 'apple': case 'nutrition': case 'food': return LucideIcons.apple300;
      case 'heart': case 'health': return LucideIcons.heart300;
      case 'bed': case 'sleep': return LucideIcons.bedDouble300;
      default: return LucideIcons.star300;
    }
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final entriesJson = json['entries'] as Map<String, dynamic>? ?? {};
    
    // Parse color dynamically (hex int string, int value, or Tailwind name string)
    Color color = AppTheme.purple;
    String colorName = 'purple';
    final rawColor = json['color'];
    if (rawColor is String) {
      if (rawColor.startsWith('#') || rawColor.startsWith('0x')) {
        final hexStr = rawColor.replaceFirst('#', '').replaceFirst('0x', '');
        color = Color(int.parse(hexStr, radix: 16) | 0xFF000000);
        colorName = json['colorName'] ?? TailwindColors.colorToName(color, isDark: false);
      } else {
        colorName = rawColor;
        color = TailwindColors.nameToColor(colorName);
      }
    } else if (rawColor is int) {
      color = Color(rawColor);
      colorName = json['colorName'] ?? TailwindColors.colorToName(color, isDark: false);
    }

    // Parse icon data seamlessly from iconData int or legacy string name
    IconData iconData = AppTheme.habitIcons[0];
    if (json['iconData'] != null) {
      iconData = IconData(
        json['iconData'],
        fontFamily: json['fontFamily'] ?? 'MaterialIcons',
        fontPackage: json['fontPackage'],
      );
    } else if (json['icon'] is String) {
      iconData = parseLegacyIconName(json['icon']);
    }

    // Parse categories dynamically
    Set<String> categories = {};
    if (json['categories'] is List) {
      categories = Set<String>.from(json['categories'].map((e) => e.toString().toLowerCase()));
    } else if (json['category'] != null) {
      if (json['category'] is String) {
        categories = {json['category'].toString().toLowerCase()};
      } else if (json['category'] is int) {
        final defaultCats = ['fitness', 'discipline', 'health', 'study', 'work'];
        final idx = (json['category'] as int).clamp(0, defaultCats.length - 1);
        categories = {defaultCats[idx]};
      }
    }

    return Habit(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name'] ?? 'Untitled Habit',
      description: json['description'] ?? '',
      iconData: iconData,
      emoji: json['emoji'] ?? '⚡',
      color: color,
      colorName: colorName,
      categories: categories,
      interval: json['interval'] != null && json['interval'] < HabitInterval.values.length
          ? HabitInterval.values[json['interval']]
          : HabitInterval.daily,
      goalCount: json['goalCount'] ?? json['completionsPerDay'] ?? json['requiredNumberOfCompletionsPerDay'] ?? 1,
      entries: entriesJson.map((key, value) => MapEntry(key, HabitEntry.fromJson(value))),
      archived: json['archived'] == true,
      enableNotes: json['enableNotes'] ?? true,
      reminderDays: json['reminderDays'] != null ? Set<int>.from(json['reminderDays']) : null,
      reminderTime: json['reminderTime'] != null ? TimeOfDay(
        hour: int.parse(json['reminderTime'].toString().split(':')[0]), 
        minute: int.parse(json['reminderTime'].toString().split(':')[1])
      ) : null,
      isInverse: json['isInverse'] == true,
      orderIndex: json['orderIndex'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() : DateTime.now(),
    );
  }
}
