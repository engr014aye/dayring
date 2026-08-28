import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/db/database.dart';

class Habit {
  final String id;
  final String name;
  final String description;
  final int colorValue;
  final String iconName;
  final String frequency;
  final DateTime createdAt;
  final bool isArchived;
  final bool isPinned;
  final bool isEdited;
  final List<String> completionDates; // dates in YYYY-MM-DD

  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
    required this.iconName,
    required this.frequency,
    required this.createdAt,
    this.isArchived = false,
    this.isPinned = false,
    this.isEdited = false,
    this.completionDates = const [],
  });

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    int? colorValue,
    String? iconName,
    String? frequency,
    DateTime? createdAt,
    bool? isArchived,
    bool? isPinned,
    bool? isEdited,
    List<String>? completionDates,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      frequency: frequency ?? this.frequency,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
      isPinned: isPinned ?? this.isPinned,
      isEdited: isEdited ?? this.isEdited,
      completionDates: completionDates ?? this.completionDates,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'colorValue': colorValue,
      'iconName': iconName,
      'frequency': frequency,
      'createdAt': createdAt.toIso8601String(),
      'isArchived': isArchived ? 1 : 0,
      'isPinned': isPinned ? 1 : 0,
      'isEdited': isEdited ? 1 : 0,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map, {List<String> completionDates = const []}) {
    return Habit(
      id: map['id'] as String,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      colorValue: map['colorValue'] as int,
      iconName: map['iconName'] as String,
      frequency: map['frequency'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isArchived: (map['isArchived'] as int? ?? 0) == 1,
      isPinned: (map['isPinned'] as int? ?? 0) == 1,
      isEdited: (map['isEdited'] as int? ?? 0) == 1,
      completionDates: completionDates,
    );
  }
}

// Simple ID generator to avoid strict external UUID package dependency issues
String generateId() {
  return DateTime.now().microsecondsSinceEpoch.toString();
}

final habitListProvider = StateNotifierProvider<HabitListNotifier, List<Habit>>((ref) {
  return HabitListNotifier();
});

class HabitListNotifier extends StateNotifier<List<Habit>> {
  HabitListNotifier() : super([]) {
    loadHabits();
  }

  final _db = AppDatabase.instance;

  Future<void> loadHabits() async {
    final habitsData = await _db.getHabits();
    final allRecords = await _db.getAllRecords();

    final List<Habit> habits = [];
    for (var data in habitsData) {
      final habitId = data['id'] as String;
      final dates = allRecords
          .where((r) => r['habitId'] == habitId)
          .map((r) => r['date'] as String)
          .toList();
      habits.add(Habit.fromMap(data, completionDates: dates));
    }
    // Sort: pinned first, then creation date descending
    habits.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    state = habits;
  }

  Future<void> addHabit({
    required String name,
    required String description,
    required int colorValue,
    required String iconName,
    required String frequency,
  }) async {
    final newHabit = Habit(
      id: generateId(),
      name: name,
      description: description,
      colorValue: colorValue,
      iconName: iconName,
      frequency: frequency,
      createdAt: DateTime.now(),
    );

    await _db.insertHabit(newHabit.toMap());
    await loadHabits();
  }

  Future<void> updateHabit(Habit habit) async {
    await _db.updateHabit(habit.toMap());
    await loadHabits();
  }

  Future<void> deleteHabit(String id) async {
    await _db.deleteHabit(id);
    state = state.where((h) => h.id != id).toList();
  }

  Future<void> togglePinHabit(String id) async {
    final index = state.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final habit = state[index];
    final updated = habit.copyWith(isPinned: !habit.isPinned);
    await _db.updateHabit(updated.toMap());
    await loadHabits();
  }

  Future<void> toggleHabitCompletion(String habitId, String date) async {
    final habitIndex = state.indexWhere((h) => h.id == habitId);
    if (habitIndex == -1) return;

    final habit = state[habitIndex];
    final isCompleted = habit.completionDates.contains(date);

    final List<String> updatedDates = List.from(habit.completionDates);
    if (isCompleted) {
      updatedDates.remove(date);
      await _db.deleteRecord(habitId, date);
    } else {
      updatedDates.add(date);
      await _db.insertRecord(habitId, date);
    }

    state = [
      for (final h in state)
        if (h.id == habitId) h.copyWith(completionDates: updatedDates) else h
    ];
  }

  Future<void> generateMockData() async {
    await _db.clearDatabase();
    
    final todayStr = _formatDate(DateTime.now());
    final yesterdayStr = _formatDate(DateTime.now().subtract(const Duration(days: 1)));
    final dayBeforeYesterdayStr = _formatDate(DateTime.now().subtract(const Duration(days: 2)));
    final threeDaysAgoStr = _formatDate(DateTime.now().subtract(const Duration(days: 3)));
    final fourDaysAgoStr = _formatDate(DateTime.now().subtract(const Duration(days: 4)));
    final fiveDaysAgoStr = _formatDate(DateTime.now().subtract(const Duration(days: 5)));

    final mockHabits = [
      Habit(
        id: 'mock_1',
        name: 'Morning Meditation',
        description: '10 mins of mindfulness practice',
        colorValue: 0xFF8B5CF6, // Purple
        iconName: 'self_improvement',
        frequency: 'Daily',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        completionDates: [todayStr, yesterdayStr, dayBeforeYesterdayStr, threeDaysAgoStr, fiveDaysAgoStr],
      ),
      Habit(
        id: 'mock_2',
        name: 'Hydrate 3L Water',
        description: 'Drink water consistently throughout the day',
        colorValue: 0xFF3B82F6, // Blue
        iconName: 'water_drop',
        frequency: 'Daily',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        completionDates: [todayStr, yesterdayStr, dayBeforeYesterdayStr, threeDaysAgoStr, fourDaysAgoStr],
      ),
      Habit(
        id: 'mock_3',
        name: 'Evening Reading',
        description: 'Read 15 pages of a book',
        colorValue: 0xFFEC4899, // Pink
        iconName: 'menu_book',
        frequency: 'Daily',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        completionDates: [yesterdayStr, dayBeforeYesterdayStr, threeDaysAgoStr],
      ),
    ];

    for (var h in mockHabits) {
      await _db.insertHabit(h.toMap());
      for (var d in h.completionDates) {
        await _db.insertRecord(h.id, d);
      }
    }
    
    await loadHabits();
  }

  Future<void> resetAll() async {
    await _db.clearDatabase();
    state = [];
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
