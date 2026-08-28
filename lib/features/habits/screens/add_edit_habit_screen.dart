import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habit_providers.dart';
import '../../../core/theme/app_colors.dart';

class AddEditHabitScreen extends ConsumerStatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  ConsumerState<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends ConsumerState<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late int _selectedColorValue;
  late String _selectedIconName;
  late String _selectedFrequency;

  final List<Map<String, dynamic>> _availableIcons = [
    {'name': 'self_improvement', 'icon': Icons.self_improvement_rounded},
    {'name': 'water_drop', 'icon': Icons.water_drop_rounded},
    {'name': 'menu_book', 'icon': Icons.menu_book_rounded},
    {'name': 'fitness_center', 'icon': Icons.fitness_center_rounded},
    {'name': 'directions_run', 'icon': Icons.directions_run_rounded},
    {'name': 'code', 'icon': Icons.code_rounded},
    {'name': 'bedtime', 'icon': Icons.bedtime_rounded},
    {'name': 'favorite', 'icon': Icons.favorite_rounded},
  ];

  final List<String> _frequencies = ['Daily', 'Weekly', 'Biweekly'];

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _nameController = TextEditingController(text: h?.name ?? '');
    _descController = TextEditingController(text: h?.description ?? '');
    _selectedColorValue = h?.colorValue ?? AppColors.habitColors.first.value;
    _selectedIconName = h?.iconName ?? 'self_improvement';
    _selectedFrequency = h?.frequency ?? 'Daily';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (widget.habit == null) {
      ref.read(habitListProvider.notifier).addHabit(
            name: _nameController.text.trim(),
            description: _descController.text.trim(),
            colorValue: _selectedColorValue,
            iconName: _selectedIconName,
            frequency: _selectedFrequency,
          );
    } else {
      final updated = widget.habit!.copyWith(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        colorValue: _selectedColorValue,
        iconName: _selectedIconName,
        frequency: _selectedFrequency,
        isEdited: true,
      );
      ref.read(habitListProvider.notifier).updateHabit(updated);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.habit != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF48484A) : const Color(0xFFD1D1D6),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
              // iOS-Style Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    Text(
                      isEdit ? 'Edit Habit' : 'New Habit',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    TextButton(
                      onPressed: _save,
                      child: const Text(
                        'Done',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 0.5),
              // Inputs Container
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Habit Name Input
                      TextFormField(
                        controller: _nameController,
                        autofocus: !isEdit,
                        decoration: const InputDecoration(
                          labelText: 'Habit Name',
                          hintText: 'e.g., Morning Meditation',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Habit Description Input
                      TextFormField(
                        controller: _descController,
                        decoration: const InputDecoration(
                          labelText: 'Description (Optional)',
                          hintText: 'e.g., 10 minutes daily',
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Frequency Selector
                      Text(
                        'FREQUENCY',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedFrequency,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        items: _frequencies
                            .map((freq) => DropdownMenuItem(
                                  value: freq,
                                  child: Text(freq),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedFrequency = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      // Color Picker Grid
                      Text(
                        'COLOR PALETTE',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: AppColors.habitColors.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final color = AppColors.habitColors[index];
                            final isSelected = _selectedColorValue == color.value;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedColorValue = color.value;
                                });
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: isDark ? Colors.white : Colors.black,
                                          width: 3.0,
                                        )
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Icon Picker Grid
                      Text(
                        'HABIT ICON',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _availableIcons.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, index) {
                          final item = _availableIcons[index];
                          final iconName = item['name'] as String;
                          final iconData = item['icon'] as IconData;
                          final isSelected = _selectedIconName == iconName;
                          final color = Color(_selectedColorValue);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedIconName = iconName;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected ? color : color.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                iconData,
                                color: isSelected ? Colors.white : color,
                                size: 26,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
