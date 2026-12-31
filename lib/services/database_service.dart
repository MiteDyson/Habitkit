import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/habit.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('habitkit.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Habits table
    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        iconData INTEGER,
        fontFamily TEXT,
        fontPackage TEXT,
        emoji TEXT,
        color INTEGER,
        colorName TEXT,
        categories TEXT,
        interval INTEGER,
        goalCount INTEGER,
        archived INTEGER,
        enableNotes INTEGER,
        reminderDays TEXT,
        reminderTime TEXT,
        isInverse INTEGER,
        orderIndex INTEGER,
        createdAt TEXT
      )
    ''');

    // Entries table
    await db.execute('''
      CREATE TABLE habit_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habitId TEXT NOT NULL,
        dateKey TEXT NOT NULL,
        status INTEGER NOT NULL,
        note TEXT,
        currentCompletions INTEGER NOT NULL,
        UNIQUE(habitId, dateKey),
        FOREIGN KEY (habitId) REFERENCES habits (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- CRUD Operations for Habits ---
  
  Future<void> insertHabit(Habit habit) async {
    final db = await instance.database;
    final batch = db.batch();
    batch.insert('habits', _habitToMap(habit), conflictAlgorithm: ConflictAlgorithm.replace);
    habit.entries.forEach((dateKey, entry) {
      batch.insert(
        'habit_entries',
        {
          'habitId': habit.id,
          'dateKey': dateKey,
          'status': entry.status.index,
          'note': entry.note,
          'currentCompletions': entry.currentCompletions,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    await batch.commit(noResult: true);
  }

  Future<void> replaceAllHabits(List<Habit> habits) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete('habit_entries');
      await txn.delete('habits');
      final batch = txn.batch();
      for (final habit in habits) {
        batch.insert('habits', _habitToMap(habit), conflictAlgorithm: ConflictAlgorithm.replace);
        habit.entries.forEach((dateKey, entry) {
          batch.insert(
            'habit_entries',
            {
              'habitId': habit.id,
              'dateKey': dateKey,
              'status': entry.status.index,
              'note': entry.note,
              'currentCompletions': entry.currentCompletions,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        });
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await instance.database;
    await db.update('habits', _habitToMap(habit), where: 'id = ?', whereArgs: [habit.id]);
  }

  Future<void> deleteHabit(String id) async {
    final db = await instance.database;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }
  
  Future<List<Habit>> getAllHabits() async {
    final db = await instance.database;
    final habitMaps = await db.query('habits', orderBy: 'orderIndex ASC');
    final entryMaps = await db.query('habit_entries');

    // Group entries by habitId
    Map<String, Map<String, HabitEntry>> entriesByHabit = {};
    for (var map in entryMaps) {
      final habitId = map['habitId'] as String;
      final dateKey = map['dateKey'] as String;
      entriesByHabit.putIfAbsent(habitId, () => {});
      entriesByHabit[habitId]![dateKey] = HabitEntry(
        status: HabitStatus.values[map['status'] as int],
        note: map['note'] as String?,
        currentCompletions: map['currentCompletions'] as int,
      );
    }

    return habitMaps.map((map) => _mapToHabit(map, entriesByHabit[map['id'] as String] ?? {})).toList();
  }

  Future<void> clearAllData() async {
     final db = await instance.database;
     await db.delete('habit_entries');
     await db.delete('habits');
  }
  
  // --- CRUD Operations for Entries ---
  
  Future<void> insertEntry(String habitId, String dateKey, HabitEntry entry) async {
    final db = await instance.database;
    await db.insert(
      'habit_entries',
      {
        'habitId': habitId,
        'dateKey': dateKey,
        'status': entry.status.index,
        'note': entry.note,
        'currentCompletions': entry.currentCompletions,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Mappers ---

  Map<String, dynamic> _habitToMap(Habit habit) {
    return {
      'id': habit.id,
      'name': habit.name,
      'description': habit.description,
      'iconData': habit.iconData.codePoint,
      'fontFamily': habit.iconData.fontFamily,
      'fontPackage': habit.iconData.fontPackage,
      'emoji': habit.emoji,
      'color': habit.color.toARGB32(),
      'colorName': habit.colorName,
      'categories': jsonEncode(habit.categories.toList()),
      'interval': habit.interval.index,
      'goalCount': habit.goalCount,
      'archived': habit.archived ? 1 : 0,
      'enableNotes': habit.enableNotes ? 1 : 0,
      'reminderDays': habit.reminderDays != null ? jsonEncode(habit.reminderDays!.toList()) : null,
      'reminderTime': habit.reminderTime != null ? '${habit.reminderTime!.hour}:${habit.reminderTime!.minute}' : null,
      'isInverse': habit.isInverse ? 1 : 0,
      'orderIndex': habit.orderIndex,
      'createdAt': habit.createdAt.toIso8601String(),
    };
  }

  Habit _mapToHabit(Map<String, dynamic> map, Map<String, HabitEntry> entries) {
    Set<int>? reminderDays;
    if (map['reminderDays'] != null) {
      reminderDays = Set<int>.from(jsonDecode(map['reminderDays'] as String));
    }
    
    TimeOfDay? reminderTime;
    if (map['reminderTime'] != null) {
      final parts = (map['reminderTime'] as String).split(':');
      if (parts.length == 2) {
        reminderTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }

    return Habit(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      iconData: IconData(
        map['iconData'] as int,
        fontFamily: map['fontFamily'] as String?,
        fontPackage: map['fontPackage'] as String?,
      ),
      emoji: map['emoji'] as String? ?? '⚡',
      color: Color(map['color'] as int),
      colorName: map['colorName'] as String,
      categories: Set<String>.from(jsonDecode(map['categories'] as String)),
      interval: HabitInterval.values[map['interval'] as int],
      goalCount: map['goalCount'] as int,
      archived: (map['archived'] as int) == 1,
      enableNotes: (map['enableNotes'] as int) == 1,
      reminderDays: reminderDays,
      reminderTime: reminderTime,
      isInverse: (map['isInverse'] as int) == 1,
      orderIndex: map['orderIndex'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      entries: entries,
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
