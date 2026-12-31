import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';

class GeneralSettingsScreen extends StatelessWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      LucideIcons.chevronLeft300,
                      size: 18,
                      color: isDark
                          ? const Color(0xFFaaaaaa)
                          : const Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'General',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    // General section
                    _settingsGroup(context, [
                      _toggleRow(
                        context,
                        'Week starts on Sunday',
                        provider.weekStartsSunday,
                        (val) => provider.setWeekStartsSunday(val),
                      ),
                      _toggleRow(
                        context,
                        'Highlight current day',
                        provider.highlightCurrentDay,
                        (val) => provider.setHighlightCurrentDay(val),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    // Dashboard View Modes
                    _sectionLabel('Dashboard View Modes'),
                    _settingsGroup(context, [
                      _toggleRow(
                        context,
                        'Show View Mode Bottom Bar',
                        provider.showViewModeBar,
                        (val) => provider.setShowViewModeBar(val),
                      ),
                      _toggleRow(
                        context,
                        'Show Category Filter',
                        provider.showCategoryFilter,
                        (val) => provider.setShowCategoryFilter(val),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    // Home Screen Widgets
                    _sectionLabel('Home Screen Widgets'),
                    _settingsGroup(context, [
                      _toggleRow(
                        context,
                        'Legacy (Performance) Mode',
                        provider.legacyPerformanceMode,
                        (val) => provider.setLegacyPerformanceMode(val),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    // Notes
                    _sectionLabel('Notes'),
                    _settingsGroup(context, [
                      _toggleRow(
                        context,
                        'Notes Autocomplete',
                        provider.notesAutocomplete,
                        (val) => provider.setNotesAutocomplete(val),
                      ),
                    ]),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: Color(0xFF666666),
        ),
      ),
    );
  }

  Widget _settingsGroup(BuildContext context, List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ThemedCard(
      color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: List.generate(children.length * 2 - 1, (index) {
          if (index.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Divider(
                height: 0.5,
                color: isDark
                    ? const Color(0xFF2a2a2a)
                    : const Color(0xFFE0E0E0),
              ),
            );
          }
          return children[index ~/ 2];
        }),
      ),
    );
  }

  Widget _toggleRow(
    BuildContext context,
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.purple,
            activeTrackColor: AppTheme.purple.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
