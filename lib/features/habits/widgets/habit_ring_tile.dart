import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habit_providers.dart';
import 'progress_ring_painter.dart';
import '../../../core/utils/streak_calculator.dart';
import '../screens/add_edit_habit_screen.dart';

class HabitRingTile extends ConsumerStatefulWidget {
  final Habit habit;
  final VoidCallback onTap;

  const HabitRingTile({
    super.key,
    required this.habit,
    required this.onTap,
  });

  @override
  ConsumerState<HabitRingTile> createState() => _HabitRingTileState();
}

class _HabitRingTileState extends ConsumerState<HabitRingTile> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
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

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void _openEditHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddEditHabitScreen(habit: widget.habit),
      ),
    );
  }

  void _showContextActionSheet(BuildContext context) {
    final habitsNotifier = ref.read(habitListProvider.notifier);
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Actions for "${widget.habit.name}"'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              habitsNotifier.togglePinHabit(widget.habit.id);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.habit.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(widget.habit.isPinned ? 'Unpin from Top' : 'Pin to Top'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _openEditHabitSheet(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                const Text('Edit Habit Loop'),
              ],
            ),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline_rounded, color: CupertinoColors.destructiveRed, size: 20),
                const SizedBox(width: 8),
                const Text('Delete Habit Loop'),
              ],
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) async {
    return await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Habit Loop?'),
        content: Text(
            'Are you sure you want to delete "${widget.habit.name}"? All completion history will be permanently erased.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              ref.read(habitListProvider.notifier).deleteHabit(widget.habit.id);
              Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayStr = _formatDate(DateTime.now());
    final isCompletedToday = widget.habit.completionDates.contains(todayStr);
    final streak = StreakCalculator.calculateCurrentStreak(widget.habit.completionDates);
    final color = Color(widget.habit.colorValue);

    return Dismissible(
      key: ValueKey('habit_${widget.habit.id}_${widget.habit.isPinned}_${widget.habit.isEdited}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Swipe Left: Delete
          return await _showDeleteConfirmation(context);
        } else {
          // Swipe Right: Edit
          _openEditHabitSheet(context);
          return false; // Bounces back tile, keeping in list
        }
      },
      // Swipe backgrounds
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: const Color(0xFF007AFF), // iOS Blue
        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 26),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFF453A), // iOS Red
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 26),
      ),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTapDown: (_) => _animController.forward(),
              onTapUp: (_) {
                _animController.reverse();
                widget.onTap();
              },
              onTapCancel: () => _animController.reverse(),
              onLongPress: () => _showContextActionSheet(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                child: Row(
                  children: [
                    // Interactive Hero Ring
                    GestureDetector(
                      onTap: () {
                        ref.read(habitListProvider.notifier).toggleHabitCompletion(widget.habit.id, todayStr);
                      },
                      child: Hero(
                        tag: 'habit_ring_${widget.habit.id}',
                        flightShuttleBuilder: (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
                          return Material(color: Colors.transparent, child: toHeroContext.widget);
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 58,
                              height: 58,
                              child: CustomPaint(
                                painter: ProgressRingPainter(
                                  progress: isCompletedToday ? 1.0 : 0.0,
                                  color: color,
                                  strokeWidth: 5.0,
                                ),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              curve: Curves.easeOutBack,
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompletedToday ? color : color.withValues(alpha: 0.08),
                              ),
                              child: Icon(
                                _getIconData(widget.habit.iconName),
                                color: isCompletedToday ? Colors.white : color,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Info details
                    Expanded(
                      child: Hero(
                        tag: 'habit_info_${widget.habit.id}',
                        flightShuttleBuilder: (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
                          return Material(color: Colors.transparent, child: toHeroContext.widget);
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (widget.habit.isPinned) ...[
                                  Icon(
                                    Icons.push_pin_rounded,
                                    size: 14,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Expanded(
                                  child: Text(
                                    widget.habit.name,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          decoration: isCompletedToday ? TextDecoration.lineThrough : null,
                                          color: isCompletedToday
                                              ? Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.4)
                                              : Theme.of(context).textTheme.titleLarge?.color,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.habit.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.habit.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      color: isCompletedToday
                                          ? Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.3)
                                          : Theme.of(context).textTheme.bodyMedium?.color,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Right section containing Streak and optionally the (edited) indicator underneath
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: streak > 0 ? color.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                color: streak > 0 ? color : Colors.grey,
                                size: 15,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '$streak',
                                style: TextStyle(
                                  color: streak > 0 ? color : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.habit.isEdited) ...[
                          const SizedBox(height: 4),
                          const Text(
                            '(edited)',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
