import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'tables.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dayrings.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3, // Bumping version to trigger onUpgrade
      onCreate: _createDB,
      onConfigure: _onConfigure,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE habits ADD COLUMN isPinned INTEGER DEFAULT 0');
      } catch (e) {
        // Column might already exist
      }
      try {
        await db.execute('ALTER TABLE habits ADD COLUMN isEdited INTEGER DEFAULT 0');
      } catch (e) {
        // Column might already exist
      }
    }
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    await db.execute(DatabaseTables.createHabitsTableSql);
    await db.execute(DatabaseTables.createHabitRecordsTableSql);
    await db.execute(DatabaseTables.createSettingsTableSql);
  }

  // --- Habits Operations ---
  Future<void> insertHabit(Map<String, dynamic> habitRow) async {
    final db = await instance.database;
    await db.insert(
      DatabaseTables.habitsTable,
      habitRow,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getHabits() async {
    final db = await instance.database;
    return await db.query(
      DatabaseTables.habitsTable,
      where: 'isArchived = 0',
      orderBy: 'createdAt DESC',
    );
  }

  Future<void> updateHabit(Map<String, dynamic> habitRow) async {
    final db = await instance.database;
    await db.update(
      DatabaseTables.habitsTable,
      habitRow,
      where: 'id = ?',
      whereArgs: [habitRow['id']],
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = await instance.database;
    await db.delete(
      DatabaseTables.habitsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Habit Records Operations ---
  Future<void> insertRecord(String habitId, String date) async {
    final db = await instance.database;
    await db.insert(
      DatabaseTables.habitRecordsTable,
      {
        'habitId': habitId,
        'date': date,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> deleteRecord(String habitId, String date) async {
    final db = await instance.database;
    await db.delete(
      DatabaseTables.habitRecordsTable,
      where: 'habitId = ? AND date = ?',
      whereArgs: [habitId, date],
    );
  }

  Future<List<Map<String, dynamic>>> getRecordsForHabit(String habitId) async {
    final db = await instance.database;
    return await db.query(
      DatabaseTables.habitRecordsTable,
      where: 'habitId = ?',
      whereArgs: [habitId],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    final db = await instance.database;
    return await db.query(DatabaseTables.habitRecordsTable);
  }

  // --- Settings Operations ---
  Future<void> setSetting(String key, String value) async {
    final db = await instance.database;
    await db.insert(
      DatabaseTables.settingsTable,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await instance.database;
    final maps = await db.query(
      DatabaseTables.settingsTable,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isNotEmpty) {
      return maps.first['value'] as String?;
    }
    return null;
  }

  Future<void> clearDatabase() async {
    final db = await instance.database;
    await db.delete(DatabaseTables.habitRecordsTable);
    await db.delete(DatabaseTables.habitsTable);
    await db.delete(DatabaseTables.settingsTable);
  }
}
