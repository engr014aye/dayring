import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habit_providers.dart';
import '../widgets/habit_ring_tile.dart';
import '../widgets/progress_ring_painter.dart';
import 'add_edit_habit_screen.dart';
import 'habit_detail_screen.dart';
import '../../settings/screens/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  List<DateTime> _getCurrentWeekDays() {
    final now = DateTime.now();
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1)); // Monday
    return List.generate(7, (index) => firstDayOfWeek.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final todayStr = _formatDate(DateTime.now());

    final totalHabits = habits.length;
    final completedHabits = habits.where((h) => h.completionDates.contains(todayStr)).length;
    final globalProgress = totalHabits > 0 ? completedHabits / totalHabits : 0.0;

    final weekDays = _getCurrentWeekDays();
    final List<String> weekLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), // iOS Rubber-band Physics
        slivers: [
          // iOS Style App Bar
          SliverAppBar(
            pinned: true,
            expandedHeight: 110.0,
            collapsedHeight: 60.0,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: const Text('Dayrings'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 22),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 12),
              centerTitle: false,
              title: LayoutBuilder(
                builder: (context, constraints) {
                  // Only show larger subtitle when expanded
                  final isExpanded = constraints.maxHeight > 85;
                  return isExpanded
                      ? const Text(
                          'Today\'s Loops',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        )
                      : const SizedBox.shrink();
                },
              ),
            ),
          ),
          // iOS Weekly Strip Component
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (index) {
                        final date = weekDays[index];
                        final dateStr = _formatDate(date);
                        final isToday = dateStr == todayStr;

                        // Calculate completed for this day
                        final completions = habits.where((h) => h.completionDates.contains(dateStr)).length;
                        final isFullyCompleted = totalHabits > 0 && completions == totalHabits;
                        final isPartiallyCompleted = completions > 0 && completions < totalHabits;

                        return Column(
                          children: [
                            Text(
                              weekLabels[index],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                color: isToday ? Theme.of(context).colorScheme.primary : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isFullyCompleted
                                    ? Theme.of(context).colorScheme.primary
                                    : isPartiallyCompleted
                                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                                        : Colors.grey.withValues(alpha: 0.08),
                                border: isToday
                                    ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5)
                                    : isPartiallyCompleted
                                        ? Border.all(color: Theme.of(context).colorScheme.primary, width: 0.5)
                                        : null,
                              ),
                              child: Center(
                                child: Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isFullyCompleted
                                        ? Colors.white
                                        : isToday
                                            ? Theme.of(context).colorScheme.primary
                                            : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Ring Summary Dashboard Panel
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF1C1C1E)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF2C2C2E)
                        : const Color(0xFFE5E5EA),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 76,
                          height: 76,
                          child: CustomPaint(
                            painter: ProgressRingPainter(
                              progress: globalProgress,
                              color: Theme.of(context).colorScheme.primary,
                              strokeWidth: 6.0,
                            ),
                          ),
                        ),
                        Text(
                          totalHabits > 0 ? '${(globalProgress * 100).toInt()}%' : '0%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Progress",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            totalHabits > 0
                                ? '$completedHabits of $totalHabits loops completed'
                                : 'No active loops tracked today',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20.0, top: 20.0, bottom: 8.0),
              child: Text(
                'YOUR RINGS',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          ),
          // Habit Items list
          if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.donut_large_rounded,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Start completing your loops!',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              letterSpacing: -0.2,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create a new custom habit loop or load developer demo loops from settings.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _openAddHabitSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Your First Habit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final habit = habits[index];
                    return HabitRingTile(
                      habit: habit,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HabitDetailScreen(habitId: habit.id),
                          ),
                        );
                      },
                    );
                  },
                  childCount: habits.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: habits.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _openAddHabitSheet(context),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: const CircleBorder(),
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
    );
  }

  void _openAddHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // enables custom border radius drawing
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, // adjusts for keyboard overlay
        ),
        child: const AddEditHabitScreen(),
      ),
    );
  }
}
