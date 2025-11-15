import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<void> initDB() async {
    if (kIsWeb) {
      // nothing to initialize for web (we use SharedPreferences fallback)
      return;
    }
    await database;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        priority INTEGER NOT NULL,
        description TEXT,
        isCompleted INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertTask(TaskItem task) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final key = 'tasks_json';
      final raw = prefs.getString(key);
      final List<Map<String, dynamic>> items = raw == null
          ? []
          : (json.decode(raw) as List<dynamic>).cast<Map<String, dynamic>>();

      // assign an id if missing
      final id = task.id ?? DateTime.now().millisecondsSinceEpoch;
      final map = task.toJson();
      map['id'] = id;
      items.add(map);
      await prefs.setString(key, json.encode(items));
      return id;
    }

    final db = await instance.database;
    return await db.insert('tasks', task.toJson());
  }

  Future<List<TaskItem>> getAllTasks() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final key = 'tasks_json';
      final raw = prefs.getString(key);
      if (raw == null) return [];
      final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
      final maps = decoded.cast<Map<String, dynamic>>();
      // sort by id desc if id is numeric timestamp
      maps.sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));
      return maps.map((m) => TaskItem.fromJson(m)).toList();
    }

    final db = await instance.database;
    final maps = await db.query('tasks', orderBy: 'id DESC');
    return maps.map((m) => TaskItem.fromJson(m)).toList();
  }

  Future<int> deleteTask(int id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final key = 'tasks_json';
      final raw = prefs.getString(key);
      if (raw == null) return 0;
      final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
      final items = decoded.cast<Map<String, dynamic>>();
      final before = items.length;
      items.removeWhere((m) => m['id'] == id);
      await prefs.setString(key, json.encode(items));
      return before - items.length;
    }

    final db = await instance.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
