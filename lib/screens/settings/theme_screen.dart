import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/habit_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';

class ThemeScreen extends StatelessWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        color: isDark
                            ? const Color(0xFF1a1a1a)
                            : const Color(0xFFF0F0F0),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.chevronLeft300,
                        size: 14,
                        color: isDark
                            ? const Color(0xFFaaaaaa)
                            : const Color(0xFF666666),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Theme',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MODE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ThemedCard(
                    color: isDark
                        ? const Color(0xFF1a1a1a)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      children: [
                        _themeRow(
                          context,
                          'System',
                          provider.themeMode == ThemeMode.system,
                          () => provider.setThemeMode(ThemeMode.system),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 14),
                          child: Divider(
                            height: 0.5,
                            color: isDark
                                ? const Color(0xFF2a2a2a)
                                : const Color(0xFFE0E0E0),
                          ),
                        ),
                        _themeRow(
                          context,
                          'Light',
                          provider.themeMode == ThemeMode.light,
                          () => provider.setThemeMode(ThemeMode.light),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 14),
                          child: Divider(
                            height: 0.5,
                            color: isDark
                                ? const Color(0xFF2a2a2a)
                                : const Color(0xFFE0E0E0),
                          ),
                        ),
                        _themeRow(
                          context,
                          'Dark',
                          provider.themeMode == ThemeMode.dark,
                          () => provider.setThemeMode(ThemeMode.dark),
                        ),
                        // Turns the tinted dark-mode backgrounds on or off
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            title: const Text('Enable gradient'),
                            value: provider.gradientEnabled,
                            onChanged: provider.setGradientEnabled,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _themeRow(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            if (isSelected)
              const Icon(
                LucideIcons.check300,
                color: AppTheme.purple,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
