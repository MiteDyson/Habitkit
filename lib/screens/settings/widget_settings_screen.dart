import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/habit_grid.dart';

/// Previews the three widgets and sets the default habits for new ones.
class WidgetSettingsScreen extends StatelessWidget {
  final int initialTab; // 0 = 4 habits, 1 = single, 2 = all
  const WidgetSettingsScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final habits = provider.habits;
    final picked = [
      for (final id in provider.widgetHabitIds)
        ...habits.where((h) => h.id == id),
    ];
    final matches = habits.where((h) => h.id == provider.singleWidgetHabitId);
    final single = matches.isNotEmpty ? matches.first : habits.firstOrNull;

    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home screen widgets'),
          bottom: const TabBar(
            tabs: [Tab(text: '4 habits'), Tab(text: 'Single'), Tab(text: 'All')],
          ),
        ),
        body: TabBarView(
          children: [
            _page(
              context,
              hint: 'Choose up to 4. Tap a widget\'s title to give it its own set.',
              preview: _list(context, picked.isEmpty ? habits.take(4) : picked),
              choices: [
                for (final h in habits)
                  CheckboxListTile(
                    title: Text(h.name),
                    value: provider.widgetHabitIds.contains(h.id),
                    onChanged: (_) => provider.toggleWidgetHabit(h.id),
                  ),
              ],
            ),
            _page(
              context,
              hint: 'One row shows 5 days, larger shows a heatmap, about 4x4 '
                  'shows the month. Tap a widget to change its habit.',
              preview: single == null
                  ? const Text('Add a habit first')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(single.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        HabitGrid(habit: single, numberOfWeeks: 20),
                      ],
                    ),
              choices: [
                for (final h in habits)
                  ListTile(
                    title: Text(h.name),
                    trailing: h.id == single?.id ? const Icon(Icons.check) : null,
                    onTap: () => provider.setSingleWidgetHabitId(h.id),
                  ),
              ],
            ),
            _page(
              context,
              hint: 'Shows every habit. Resize it to see more, or scroll.',
              preview: _list(context, habits),
              choices: const [],
            ),
          ],
        ),
      ),
    );
  }

  /// Shared layout: preview card, one line of help, then the choices.
  Widget _page(BuildContext context,
      {required Widget preview,
      required String hint,
      required List<Widget> choices}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141416) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isDark ? Colors.white12 : Colors.black),
          ),
          child: preview,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(hint, style: const TextStyle(color: Colors.grey)),
        ),
        ...choices,
      ],
    );
  }

  /// Seven-day rows, as drawn by the list widgets.
  Widget _list(BuildContext context, Iterable<Habit> habits) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    if (habits.isEmpty) return const Text('Add a habit first');
    return Column(
      children: [
        for (final h in habits)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Icon(h.iconData,
                    size: 16,
                    color: TailwindColors.getBaseColor(h.colorName,
                        isDark: isDark)),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(h.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                for (var ago = 6; ago >= 0; ago--)
                  _square(h, DateTime(now.year, now.month, now.day - ago),
                      ago == 0, isDark),
              ],
            ),
          ),
      ],
    );
  }

  /// Faded until completed; today is outlined.
  Widget _square(Habit h, DateTime date, bool today, bool isDark) {
    final color = TailwindColors.getBaseColor(h.colorName, isDark: isDark);
    final done = h.getEntry(date).status == HabitStatus.done;
    return Container(
      width: 17,
      height: 17,
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: done ? color : color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(5),
        border: today
            ? Border.all(
                color: (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.65))
            : null,
      ),
    );
  }
}
