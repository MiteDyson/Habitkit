import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';
import '../settings/icon_picker_screen.dart';
import '../settings/reminder_screen.dart';
import '../settings/streak_goal_screen.dart';

import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? habitToEdit;
  const AddHabitScreen({super.key, this.habitToEdit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  int _goalCount = 1;
  int _completionsPerDay = 1;
  HabitInterval _interval = HabitInterval.daily;
  IconData _selectedIcon = AppTheme.habitIcons[0];
  String _selectedColorName = 'purple';
  Color? _customColor;
  Set<String> _selectedCategories = {'discipline'};
  String _streakGoal = 'None';
  Set<int> _reminderDays = {};
  TimeOfDay _reminderTime = const TimeOfDay(hour: 12, minute: 0);
  bool _enableNotes = true;
  bool _isInverse = false;

  @override
  void initState() {
    super.initState();
    if (widget.habitToEdit != null) {
      final h = widget.habitToEdit!;
      _nameController.text = h.name;
      _descController.text = h.description;
      _goalCount = h.goalCount;
      _completionsPerDay =
          h.goalCount; // Fallback or if there's a separate field
      _interval = h.interval;
      _selectedIcon = h.iconData;
      _selectedColorName = h.colorName;
      if (!TailwindColors.colorNames.contains(h.colorName)) {
        _customColor = h.color;
      }
      _selectedCategories = Set.from(h.categories);
      _enableNotes = h.enableNotes;
      _isInverse = h.isInverse;
      _reminderDays = h.reminderDays ?? {};
      _reminderTime = h.reminderTime ?? const TimeOfDay(hour: 12, minute: 0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Nav header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? const Color(0xFF1a1a1a)
                                : const Color(0xFFF0F0F0),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.x300,
                        size: 16,
                        color:
                            isDark
                                ? const Color(0xFFaaaaaa)
                                : const Color(0xFF666666),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.habitToEdit != null ? 'Edit Habit' : 'New Habit',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            // Form bo
            // dy
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
                children: [
                  const SizedBox(height: 16),

                  _label('Name'),
                  _textField(_nameController, 'e.g. Morning run'),
                  _label('Description'),
                  _textField(_descController, 'Optional'),

                  // Streak Goal & Reminder
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Streak Goal'),
                            _selectorField(
                              _streakGoal,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => StreakGoalScreen(
                                          initialInterval: _interval,
                                          initialGoalCount: _goalCount,
                                        ),
                                  ),
                                );
                                if (result != null) {
                                  setState(() {
                                    _interval = result['interval'];
                                    _goalCount = result['goalCount'];
                                    if (_interval == HabitInterval.none) {
                                      _streakGoal = 'None';
                                    } else {
                                      _streakGoal =
                                          '$_goalCount / ${_getIntervalString(_interval)}';
                                    }
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Reminder'),
                            _selectorField(
                              _getReminderText(context),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => ReminderScreen(
                                          initialDays: _reminderDays,
                                          initialTime: _reminderTime,
                                        ),
                                  ),
                                );
                                if (result != null) {
                                  setState(() {
                                    _reminderDays = result['days'];
                                    _reminderTime = result['time'];
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  _label('Categories'),
                  _selectorField(
                    _selectedCategories.isNotEmpty
                        ? _selectedCategories
                            .map(
                              (c) => c
                                  .split(' ')
                                  .map(
                                    (w) =>
                                        w.isNotEmpty
                                            ? '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
                                            : '',
                                  )
                                  .join(' '),
                            )
                            .join(', ')
                        : 'None',
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor:
                            isDark ? const Color(0xFF1a1a1a) : Colors.white,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (ctx) {
                          bool isCreatingCustom = false;
                          IconData customIcon = LucideIcons.lineChart300;
                          final customCtrl = TextEditingController();
                          return StatefulBuilder(
                            builder: (ctx, setModalState) {
                              final allCategories = {
                                'Art': LucideIcons.palette300,
                                'Discipline': LucideIcons.brain300,
                                'Finances': LucideIcons.dollarSign300,
                                'Fitness': LucideIcons.dumbbell300,
                                'Goals': LucideIcons.target300,
                                'Health': LucideIcons.heart300,
                                'Nutrition': LucideIcons.utensils300,
                                'Social': LucideIcons.users300,
                                'Study': LucideIcons.graduationCap300,
                                'Work': LucideIcons.briefcase300,
                                'Other': LucideIcons.layoutDashboard300,
                                'Morning': LucideIcons.sun300,
                                'Day': LucideIcons.sunset300,
                                'Evening': LucideIcons.moon300,
                              };

                              // Add any selected categories that aren't in the default list
                              for (String cat in _selectedCategories) {
                                String capCat = cat
                                    .split(' ')
                                    .map(
                                      (w) =>
                                          w.isNotEmpty
                                              ? '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
                                              : '',
                                    )
                                    .join(' ');
                                if (!allCategories.containsKey(capCat)) {
                                  allCategories[capCat] = LucideIcons.tag300;
                                }
                              }

                              return SafeArea(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom:
                                        MediaQuery.of(ctx).viewInsets.bottom,
                                    left: 20,
                                    right: 20,
                                    top: 20,
                                  ),
                                  child:
                                      isCreatingCustom
                                          ? Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Center(
                                                child: Container(
                                                  width: 40,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isDark
                                                            ? const Color(
                                                              0xFF333333,
                                                            )
                                                            : const Color(
                                                              0xFFE0E0E0,
                                                            ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              Text(
                                                'Create Category',
                                                style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      isDark
                                                          ? Colors.white
                                                          : Colors.black,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Create a completely new category. Pick an icon and a name',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color:
                                                      isDark
                                                          ? const Color(
                                                            0xFFaaaaaa,
                                                          )
                                                          : const Color(
                                                            0xFF666666,
                                                          ),
                                                ),
                                              ),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  GestureDetector(
                                                    onTap: () async {
                                                      final selectedIcon =
                                                          await Navigator.push<
                                                            IconData
                                                          >(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    _,
                                                                  ) => IconPickerScreen(
                                                                    selectedIcon:
                                                                        customIcon,
                                                                  ),
                                                            ),
                                                          );
                                                      if (selectedIcon !=
                                                          null) {
                                                        setModalState(
                                                          () =>
                                                              customIcon =
                                                                  selectedIcon,
                                                        );
                                                      }
                                                    },
                                                    child: Container(
                                                      width: 56,
                                                      height: 56,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            isDark
                                                                ? const Color(
                                                                  0xFF1a1a1a,
                                                                )
                                                                : const Color(
                                                                  0xFFF0F0F0,
                                                                ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        border: Border.all(
                                                          color:
                                                              isDark
                                                                  ? const Color(
                                                                    0xFF2a2a2a,
                                                                  )
                                                                  : const Color(
                                                                    0xFFE0E0E0,
                                                                  ),
                                                        ),
                                                      ),
                                                      child: Icon(
                                                        customIcon,
                                                        color:
                                                            isDark
                                                                ? Colors.white
                                                                : Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 56,
                                                      child: TextField(
                                                        controller: customCtrl,
                                                        style: TextStyle(
                                                          color:
                                                              isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .black,
                                                        ),
                                                        decoration: InputDecoration(
                                                          hintText:
                                                              'Fitness, Finance, Personal, ...',
                                                          hintStyle: TextStyle(
                                                            color:
                                                                isDark
                                                                    ? const Color(
                                                                      0xFF666666,
                                                                    )
                                                                    : const Color(
                                                                      0xFF999999,
                                                                    ),
                                                          ),
                                                          filled: true,
                                                          fillColor:
                                                              isDark
                                                                  ? const Color(
                                                                    0xFF1a1a1a,
                                                                  )
                                                                  : const Color(
                                                                    0xFFF0F0F0,
                                                                  ),
                                                          border: OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                            borderSide:
                                                                BorderSide.none,
                                                          ),
                                                          contentPadding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 16,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  GestureDetector(
                                                    onTap: () {
                                                      setModalState(
                                                        () =>
                                                            isCreatingCustom =
                                                                false,
                                                      );
                                                    },
                                                    child: Container(
                                                      width: 56,
                                                      height: 56,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            isDark
                                                                ? const Color(
                                                                  0xFF1a1a1a,
                                                                )
                                                                : const Color(
                                                                  0xFFF0F0F0,
                                                                ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                      child: Icon(
                                                        LucideIcons
                                                            .chevronLeft300,
                                                        size: 20,
                                                        color:
                                                            isDark
                                                                ? Colors.white
                                                                : Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 56,
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          if (customCtrl.text
                                                              .trim()
                                                              .isNotEmpty) {
                                                            setModalState(() {
                                                              _selectedCategories
                                                                  .add(
                                                                    customCtrl
                                                                        .text
                                                                        .trim()
                                                                        .toLowerCase(),
                                                                  );
                                                              isCreatingCustom =
                                                                  false;
                                                            });
                                                            setState(() {});
                                                          }
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              isDark
                                                                  ? const Color(
                                                                    0xFF1a1a1a,
                                                                  )
                                                                  : const Color(
                                                                    0xFFF0F0F0,
                                                                  ),
                                                          elevation: 0,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Create',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                isDark
                                                                    ? Colors
                                                                        .white70
                                                                    : Colors
                                                                        .black87,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 20),
                                            ],
                                          )
                                          : Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Center(
                                                child: Container(
                                                  width: 40,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isDark
                                                            ? const Color(
                                                              0xFF333333,
                                                            )
                                                            : const Color(
                                                              0xFFE0E0E0,
                                                            ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              Text(
                                                'Categories',
                                                style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      isDark
                                                          ? Colors.white
                                                          : Colors.black,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Pick one or multiple categories that your habit fits in',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color:
                                                      isDark
                                                          ? const Color(
                                                            0xFFaaaaaa,
                                                          )
                                                          : const Color(
                                                            0xFF666666,
                                                          ),
                                                ),
                                              ),
                                              const SizedBox(height: 24),
                                              Wrap(
                                                spacing: 10,
                                                runSpacing: 12,
                                                children: [
                                                  ...allCategories.entries.map((
                                                    entry,
                                                  ) {
                                                    final isSelected =
                                                        _selectedCategories
                                                            .contains(
                                                              entry.key
                                                                  .toLowerCase(),
                                                            );
                                                    return GestureDetector(
                                                      onTap: () {
                                                        setModalState(() {
                                                          if (isSelected) {
                                                            _selectedCategories
                                                                .remove(
                                                                  entry.key
                                                                      .toLowerCase(),
                                                                );
                                                          } else {
                                                            _selectedCategories.add(
                                                              entry.key
                                                                  .toLowerCase(),
                                                            );
                                                          }
                                                        });
                                                        setState(
                                                          () {},
                                                        ); // Update parent screen too
                                                      },
                                                      child: ThemedCard(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 14,
                                                              vertical: 10,
                                                            ),
                                                        color:
                                                            isDark
                                                                ? (isSelected
                                                                    ? const Color(
                                                                      0xFFa855f7,
                                                                    ).withValues(
                                                                      alpha:
                                                                          0.2,
                                                                    )
                                                                    : const Color(
                                                                      0xFF1a1a1a,
                                                                    ))
                                                                : Colors.white,
                                                        border: Border.all(
                                                          color:
                                                              isSelected
                                                                  ? const Color(
                                                                    0xFFa855f7,
                                                                  )
                                                                  : (isDark
                                                                      ? const Color(
                                                                        0xFF333333,
                                                                      )
                                                                      : const Color(
                                                                        0xFFE0E0E0,
                                                                      )),
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Icon(
                                                              entry.value,
                                                              size: 16,
                                                              color:
                                                                  isSelected
                                                                      ? const Color(
                                                                        0xFFa855f7,
                                                                      )
                                                                      : (isDark
                                                                          ? Colors
                                                                              .white
                                                                          : Colors
                                                                              .black),
                                                            ),
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            Text(
                                                              entry.key,
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    isSelected
                                                                        ? FontWeight
                                                                            .bold
                                                                        : FontWeight
                                                                            .w500,
                                                                color:
                                                                    isSelected
                                                                        ? const Color(
                                                                          0xFFa855f7,
                                                                        )
                                                                        : (isDark
                                                                            ? Colors.white
                                                                            : Colors.black),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                  GestureDetector(
                                                    onTap: () {
                                                      setModalState(
                                                        () =>
                                                            isCreatingCustom =
                                                                true,
                                                      );
                                                    },
                                                    child: ThemedCard(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 14,
                                                            vertical: 10,
                                                          ),
                                                      color:
                                                          isDark
                                                              ? const Color(
                                                                0xFF1a1a1a,
                                                              )
                                                              : Colors.white,
                                                      border: Border.all(
                                                        color:
                                                            isDark
                                                                ? const Color(
                                                                  0xFF333333,
                                                                )
                                                                : const Color(
                                                                  0xFFE0E0E0,
                                                                ),
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            LucideIcons.plus300,
                                                            size: 16,
                                                            color:
                                                                isDark
                                                                    ? Colors
                                                                        .white
                                                                    : Colors
                                                                        .black,
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Text(
                                                            'Create your own',
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  isDark
                                                                      ? Colors
                                                                          .white
                                                                      : Colors
                                                                          .black,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 32),
                                              Center(
                                                child: SizedBox(
                                                  width: 180,
                                                  height: 50,
                                                  child: ThemedCard(
                                                    onTap:
                                                        () =>
                                                            Navigator.pop(ctx),
                                                    color: const Color(
                                                      0xFFa855f7,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    child: const Center(
                                                      child: Text(
                                                        'Save',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Completions Per Day inline stepper
                  _label('Completions Per Day'),
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ThemedCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              color:
                                  isDark
                                      ? const Color(0xFF1a1a1a)
                                      : const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(10),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$_completionsPerDay ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.white
                                                  : Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' /  Day',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? const Color(0xFF888888)
                                                  : const Color(0xFF666666),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 44,
                          child: ThemedCard(
                            color:
                                isDark
                                    ? const Color(0xFF1a1a1a)
                                    : const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (_completionsPerDay > 1) {
                                      setState(() => _completionsPerDay--);
                                    }
                                  },
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    color: Colors.transparent,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      LucideIcons.minus300,
                                      size: 18,
                                      color:
                                          isDark
                                              ? const Color(0xFFaaaaaa)
                                              : const Color(0xFF666666),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 20,
                                  color:
                                      isDark
                                          ? const Color(0xFF333333)
                                          : const Color(0xFFD0D0D0),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (_completionsPerDay < 36) {
                                      setState(() => _completionsPerDay++);
                                    }
                                  },
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    color: Colors.transparent,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      LucideIcons.plus300,
                                      size: 18,
                                      color:
                                          isDark
                                              ? const Color(0xFFaaaaaa)
                                              : const Color(0xFF666666),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _label('Icon'),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: 24,
                    itemBuilder: (ctx, index) {
                      if (index == 23) {
                        return GestureDetector(
                          onTap: () async {
                            final selectedIcon = await Navigator.push<IconData>(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => IconPickerScreen(
                                      selectedIcon: _selectedIcon,
                                    ),
                              ),
                            );
                            if (selectedIcon != null) {
                              setState(() => _selectedIcon = selectedIcon);
                            }
                          },
                          child: ThemedCard(
                            color:
                                isDark
                                    ? const Color(0xFF1a1a1a)
                                    : const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(8),
                            child: Center(
                              child: Icon(
                                LucideIcons.moreHorizontal300,
                                color:
                                    isDark
                                        ? const Color(0xFFaaaaaa)
                                        : const Color(0xFF666666),
                              ),
                            ),
                          ),
                        );
                      }

                      final icon = AppTheme.habitIcons[index];
                      final isSelected = icon == _selectedIcon;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedIcon = icon);
                        },
                        child: ThemedCard(
                          color:
                              isDark
                                  ? const Color(0xFF1a1a1a)
                                  : const Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(10),
                          child: Center(
                            child: Icon(
                              icon,
                              size: 19,
                              color:
                                  isSelected
                                      ? AppTheme.purple
                                      : (isDark
                                          ? const Color(0xFFaaaaaa)
                                          : const Color(0xFF666666)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  _label('Color'),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: TailwindColors.colorNames.length + 1,
                    itemBuilder: (ctx, index) {
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      if (index == TailwindColors.colorNames.length) {
                        final isCustomSelected = _customColor != null;
                        return GestureDetector(
                          onTap: _pickCustomColor,
                          child: ThemedCard(
                            color:
                                isCustomSelected
                                    ? _customColor
                                    : (isDark
                                        ? const Color(0xFF1a1a1a)
                                        : const Color(0xFFF0F0F0)),
                            borderRadius: BorderRadius.circular(8),
                            child: Center(
                              child:
                                  isCustomSelected
                                      ? Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF111111),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      )
                                      : Icon(
                                        LucideIcons.plus300,
                                        color:
                                            isDark
                                                ? const Color(0xFFaaaaaa)
                                                : const Color(0xFF666666),
                                      ),
                            ),
                          ),
                        );
                      }

                      final colorName = TailwindColors.colorNames[index];
                      final color = TailwindColors.nameToColor(colorName);
                      final isSelected =
                          _customColor == null &&
                          colorName == _selectedColorName;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorName = colorName;
                            _customColor = null;
                          });
                        },
                        child: ThemedCard(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                          child:
                              isSelected
                                  ? Center(
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF111111),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  )
                                  : const SizedBox.shrink(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Enable Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Switch(
                        value: _enableNotes,
                        onChanged: (val) => setState(() => _enableNotes = val),
                        activeColor: AppTheme.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: SizedBox(
                      width: 220,
                      height: 50,
                      child: ThemedCard(
                        onTap: _saveHabit,
                        color: AppTheme.purple,
                        borderRadius: BorderRadius.circular(8),
                        child: const Center(
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getIntervalString(HabitInterval interval) {
    switch (interval) {
      case HabitInterval.daily:
        return 'Day';
      case HabitInterval.weekly:
        return 'Week';
      case HabitInterval.monthly:
        return 'Month';
      case HabitInterval.none:
        return '';
    }
  }

  void _saveHabit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final provider = context.read<HabitProvider>();
    final habit = Habit(
      id:
          widget.habitToEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: _descController.text.trim(),
      goalCount: _completionsPerDay, // Save completions per day here
      interval: _interval,
      iconData: _selectedIcon,
      color: _customColor ?? TailwindColors.nameToColor(_selectedColorName),
      colorName: _customColor != null ? 'custom' : _selectedColorName,
      categories: _selectedCategories,
      entries: widget.habitToEdit?.entries,
      archived: widget.habitToEdit?.archived ?? false,
      enableNotes: _enableNotes,
      reminderDays: _reminderDays,
      reminderTime: _reminderTime,
      isInverse: _isInverse,
    );

    if (widget.habitToEdit != null) {
      provider.updateHabit(habit);
    } else {
      provider.addHabit(habit);
    }

    Navigator.pop(context);
  }

  void _pickCustomColor() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color pickerColor =
        _customColor ?? TailwindColors.nameToColor(_selectedColorName);
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1a1a1a) : Colors.white,
              title: Text(
                'Pick a color',
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ColorPicker(
                      pickerColor: pickerColor,
                      onColorChanged: (color) {
                        setStateDialog(() {
                          pickerColor = color;
                        });
                      },
                      pickerAreaHeightPercent: 0.8,
                      enableAlpha: false,
                      labelTypes: const [], // hide default label with dropdown
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'RGB',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Column(
                          children: [
                            Text(
                              'R',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (pickerColor.r * 255).round().toString(),
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Column(
                          children: [
                            Text(
                              'G',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (pickerColor.g * 255).round().toString(),
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Column(
                          children: [
                            Text(
                              'B',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (pickerColor.b * 255).round().toString(),
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                TextButton(
                  child: const Text(
                    'Select',
                    style: TextStyle(color: AppTheme.purple),
                  ),
                  onPressed: () {
                    setState(() {
                      _customColor = pickerColor;
                    });
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _label(String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isDark ? const Color(0xFF666666) : const Color(0xFF999999),
        ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: ThemedCard(
        color: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(10),
        child: TextField(
          controller: controller,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : Colors.black,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: isDark ? const Color(0xFF666666) : const Color(0xFFBBBBBB),
            ),
            filled: true,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectorField(String value, {VoidCallback? onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: ThemedCard(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        color: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color:
                    isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
              ),
            ),
            Icon(
              LucideIcons.chevronRight300,
              size: 14,
              color: isDark ? const Color(0xFF666666) : const Color(0xFF999999),
            ),
          ],
        ),
      ),
    );
  }

  String _getReminderText(BuildContext context) {
    if (_reminderDays.isEmpty) {
      return 'None';
    } else if (_reminderDays.length == 7) {
      return 'Daily ${_reminderTime.format(context)}';
    } else {
      return '${_reminderDays.length} days / week ${_reminderTime.format(context)}';
    }
  }
}
