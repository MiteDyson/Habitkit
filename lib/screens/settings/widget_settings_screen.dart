import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../services/home_widget_service.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';

class WidgetSettingsScreen extends StatefulWidget {
  final int initialTab;

  const WidgetSettingsScreen({super.key, this.initialTab = 0});

  @override
  State<WidgetSettingsScreen> createState() => _WidgetSettingsScreenState();
}

class _WidgetSettingsScreenState extends State<WidgetSettingsScreen> {
  late int _tab; // 0 = 4-Habit Summary, 1 = Single-Habit (3 views)

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeHabits = provider.habits;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      LucideIcons.chevronLeft300,
                      size: 20,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Home Screen Widgets',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            // Segmented switcher: 4-Habit vs Single-Habit
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1a1a1d)
                      : const Color(0xFFECECEC),
                  borderRadius: BorderRadius.circular(14),
                  border: isDark
                      ? Border.all(color: Colors.white.withValues(alpha: 0.06))
                      : Border.all(color: Colors.black, width: 1.5),
                ),
                child: Row(
                  children: [
                    _tabChip('4-Habit Summary', 0, isDark),
                    const SizedBox(width: 4),
                    _tabChip('Single Habit (3 Views)', 1, isDark),
                  ],
                ),
              ),
            ),

            Expanded(
              child: _tab == 0
                  ? _buildSummaryTab(context, provider, activeHabits, isDark)
                  : _buildSingleTab(context, provider, activeHabits, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, int index, bool isDark) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active
                ? (isDark ? const Color(0xFF9B98FF) : AppTheme.purple)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: active
                  ? Colors.white
                  : (isDark
                      ? const Color(0xFF9a9aa0)
                      : const Color(0xFF555555)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryTab(
    BuildContext context,
    HabitProvider provider,
    List<Habit> activeHabits,
    bool isDark,
  ) {
    final selectedIds = provider.widgetHabitIds;
    final displayedHabits = selectedIds.isNotEmpty
        ? selectedIds
            .map((id) {
              final m = activeHabits.where((h) => h.id == id);
              return m.isNotEmpty ? m.first : null;
            })
            .whereType<Habit>()
            .take(4)
            .toList()
        : activeHabits.take(4).toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final doneToday = displayedHabits
        .where((h) => h.getEntry(today).status == HabitStatus.done)
        .length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: _previewBox(
            isDark,
            HabitSummaryWidgetView(
              habits: displayedHabits,
              today: today,
              doneToday: doneToday,
              isDark: isDark,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              Text(
                'SELECT UP TO 4 HABITS (${displayedHabits.length}/4)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: isDark
                      ? const Color(0xFF7a7a80)
                      : const Color(0xFF666666),
                ),
              ),
              const Spacer(),
              if (selectedIds.isNotEmpty)
                GestureDetector(
                  onTap: () => provider.setWidgetHabitIds([]),
                  child: const Text(
                    'Reset to auto',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.purple,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
            itemCount: activeHabits.length,
            itemBuilder: (context, index) {
              final habit = activeHabits[index];
              final isSelected = selectedIds.contains(habit.id);
              final isMaxed = !isSelected && selectedIds.length >= 4;
              return _habitPickRow(
                context,
                habit,
                isSelected,
                isDark,
                dimmed: isMaxed,
                onTap: isMaxed
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'You can select up to 4 habits for the summary widget.',
                            ),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    : () => provider.toggleWidgetHabit(habit.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSingleTab(
    BuildContext context,
    HabitProvider provider,
    List<Habit> activeHabits,
    bool isDark,
  ) {
    final selectedId = provider.singleWidgetHabitId;
    final viewMode = provider.singleWidgetViewMode;
    Habit? selectedHabit;
    if (selectedId != null) {
      final m = activeHabits.where((h) => h.id == selectedId);
      if (m.isNotEmpty) selectedHabit = m.first;
    }
    selectedHabit ??= activeHabits.isNotEmpty ? activeHabits.first : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: _previewBox(
            isDark,
            SingleHabitWidgetView(
              habit: selectedHabit,
              viewMode: viewMode,
              isDark: isDark,
            ),
          ),
        ),
        // 3 View Mode Selector
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              _modeChip('Heatmap', LucideIcons.layoutGrid300, 0, viewMode, provider, isDark),
              const SizedBox(width: 8),
              _modeChip('5-Day', LucideIcons.listChecks300, 1, viewMode, provider, isDark),
              const SizedBox(width: 8),
              _modeChip('Monthly', LucideIcons.calendar300, 2, viewMode, provider, isDark),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'CHOOSE HABIT (RESIZABLE ON HOME SCREEN)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: isDark
                    ? const Color(0xFF7a7a80)
                    : const Color(0xFF666666),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
            itemCount: activeHabits.length,
            itemBuilder: (context, index) {
              final habit = activeHabits[index];
              final isSelected = selectedHabit?.id == habit.id;
              return _habitPickRow(
                context,
                habit,
                isSelected,
                isDark,
                onTap: () => provider.setSingleWidgetHabitId(habit.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _modeChip(
    String label,
    IconData icon,
    int mode,
    int currentMode,
    HabitProvider provider,
    bool isDark,
  ) {
    final active = currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setSingleWidgetViewMode(mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active
                ? (isDark
                    ? const Color(0xFF9B98FF).withValues(alpha: 0.2)
                    : AppTheme.purple)
                : (isDark ? const Color(0xFF151517) : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? (isDark ? const Color(0xFF9B98FF) : Colors.black)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.4)),
              width: isDark ? 1.2 : 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: active
                    ? (isDark ? const Color(0xFF9B98FF) : Colors.white)
                    : (isDark ? const Color(0xFF8e8e93) : Colors.black),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? (isDark ? const Color(0xFF9B98FF) : Colors.white)
                      : (isDark ? const Color(0xFFc7c7cc) : Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _previewBox(bool isDark, Widget child) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Colors.black,
                      offset: Offset(3, 3),
                    ),
                  ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _habitPickRow(
    BuildContext context,
    Habit habit,
    bool isSelected,
    bool isDark, {
    bool dimmed = false,
    required VoidCallback onTap,
  }) {
    final color = TailwindColors.getBaseColor(
      habit.colorName,
      isDark: isDark,
    );
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: dimmed ? 0.45 : 1.0,
        child: ThemedCard(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          color: isDark ? const Color(0xFF151517) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isDark
              ? Border.all(
                  color: isSelected
                      ? color.withValues(alpha: 0.7)
                      : Colors.white.withValues(alpha: 0.06),
                  width: isSelected ? 1.3 : 1,
                )
              : null,
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(habit.iconData, size: 17, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    if (habit.description.isNotEmpty)
                      Text(
                        habit.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFF8e8e93)
                              : const Color(0xFF666666),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? color
                        : (isDark ? const Color(0xFF55555a) : Colors.black),
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        LucideIcons.check300,
                        size: 14,
                        color: isDark ? const Color(0xFF111113) : Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
