import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habit_providers.dart';
import '../../../core/utils/streak_calculator.dart';

class HabitDetailScreen extends ConsumerWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final habitIndex = habits.indexWhere((h) => h.id == habitId);

    if (habitIndex == -1) {
      return const Scaffold(
        body: Center(child: Text('Habit not found')),
      );
    }

    final habit = habits[habitIndex];
    final color = Color(habit.colorValue);

    // Compute Streak Statistics
    final currentStreak = StreakCalculator.calculateCurrentStreak(habit.completionDates);
    final longestStreak = StreakCalculator.calculateLongestStreak(habit.completionDates);
    final completionRate = StreakCalculator.calculateCompletionRate(habit.completionDates, habit.createdAt);

    // Generate last 30 days history list
    final List<DateTime> last30Days = List.generate(30, (index) {
      return DateTime.now().subtract(Duration(days: 29 - index));
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Stats'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), // iOS Rubber-band scrolling
        padding: const EdgeInsets.all(20),
        children: [
          // Header info card with Hero Animation compatibility
          Row(
            children: [
              Hero(
                tag: 'habit_ring_${habit.id}',
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    _getIconData(habit.iconName),
                    color: color,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Hero(
                  tag: 'habit_info_${habit.id}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontSize: 22,
                              letterSpacing: -0.3,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        habit.description.isNotEmpty ? habit.description : 'No description provided',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Streak Metrics Row
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  context,
                  'Current Streak',
                  '$currentStreak',
                  'days',
                  Icons.local_fire_department_rounded,
                  Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  context,
                  'Longest Streak',
                  '$longestStreak',
                  'days',
                  Icons.emoji_events_rounded,
                  Colors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            context,
            '30-Day Completion Rate',
            '${completionRate.toStringAsFixed(1)}%',
            'percent',
            Icons.donut_large_rounded,
            color,
          ),
          const SizedBox(height: 28),
          // History Grid Section
          Text(
            '30-DAY LOOP HISTORY',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFE5E5EA),
                width: 0.5,
              ),
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: last30Days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final date = last30Days[index];
                final dateStr = _formatDate(date);
                final isCompleted = habit.completionDates.contains(dateStr);
                final isToday = dateStr == _formatDate(DateTime.now());

                return Container(
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? color
                        : isToday
                            ? color.withValues(alpha: 0.12)
                            : Colors.grey.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: isToday
                        ? Border.all(color: color, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        color: isCompleted
                            ? Colors.white
                            : isToday
                                ? color
                                : null,
                        fontWeight: isToday ? FontWeight.bold : null,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    String unit,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF2C2C2E)
              : const Color(0xFFE5E5EA),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'self_improvement':
        return Icons.self_improvement_rounded;
      case 'water_drop':
        return Icons.water_drop_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'fitness_center':
        return Icons.fitness_center_rounded;
      case 'directions_run':
        return Icons.directions_run_rounded;
      case 'code':
        return Icons.code_rounded;
      case 'bedtime':
        return Icons.bedtime_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      default:
        return Icons.task_alt_rounded;
    }
  }


}
