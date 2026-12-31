import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../widgets/themed_card.dart';
import '../habit/archived_habits_screen.dart';
import '../habit/reorder_habits_screen.dart';
import 'data_transfer_screen.dart';
import 'theme_screen.dart';
import 'general_settings_screen.dart';
import 'widget_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                      LucideIcons.x300,
                      size: 22,
                      color: isDark
                          ? const Color(0xFFaaaaaa)
                          : const Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Settings',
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


                    // App section
                    _sectionLabel('App'),
                    _settingsGroup(
                      context,
                      [
                        _settingsRow(
                          context,
                          'General',
                          LucideIcons.settings300,
                          const Color(0xFFef4444),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GeneralSettingsScreen(),
                            ),
                          ),
                        ),
                        _settingsRow(
                          context,
                          'Theme',
                          LucideIcons.palette300,
                          const Color(0xFFf97316),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ThemeScreen(),
                            ),
                          ),
                        ),
                        _settingsRow(
                          context,
                          'Archived Habits',
                          LucideIcons.archive300,
                          const Color(0xFF22c55e),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ArchivedHabitsScreen(),
                            ),
                          ),
                        ),
                        _settingsRow(
                          context,
                          'Data Import/Export',
                          LucideIcons.arrowUpDown300,
                          const Color(0xFFeab308),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DataTransferScreen(),
                            ),
                          ),
                        ),
                        _settingsRow(
                          context,
                          'Reorder Habits',
                          LucideIcons.gripVertical300,
                          const Color(0xFFec4899),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ReorderHabitsScreen(),
                            ),
                          ),
                        ),
                        _settingsRow(
                          context,
                          'Home Screen Widget',
                          LucideIcons.layoutPanelTop300,
                          const Color(0xFF8b5cf6),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WidgetSettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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

  Widget _settingsRow(
    BuildContext context,
    String label,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight300,
              size: 14,
              color: isDark
                  ? const Color(0xFF666666)
                  : const Color(0xFF999999),
            ),
          ],
        ),
      ),
    );
  }
}
