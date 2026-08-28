class DatabaseTables {
  static const String habitsTable = 'habits';
  static const String habitRecordsTable = 'habit_records';
  static const String settingsTable = 'settings';

  static const String createHabitsTableSql = '''
    CREATE TABLE habits (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      colorValue INTEGER NOT NULL,
      iconName TEXT NOT NULL,
      frequency TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      isArchived INTEGER DEFAULT 0,
      isPinned INTEGER DEFAULT 0,
      isEdited INTEGER DEFAULT 0
    )
  ''';

  static const String createHabitRecordsTableSql = '''
    CREATE TABLE habit_records (
      habitId TEXT NOT NULL,
      date TEXT NOT NULL,
      PRIMARY KEY (habitId, date),
      FOREIGN KEY (habitId) REFERENCES habits (id) ON DELETE CASCADE
    )
  ''';

  static const String createSettingsTableSql = '''
    CREATE TABLE settings (
      key TEXT PRIMARY KEY,
      value TEXT
    )
  ''';
}
