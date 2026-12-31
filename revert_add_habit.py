import os

with open('lib/screens/habit/add_habit_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("import 'package:flutter_svg/flutter_svg.dart';", "import 'package:lucide_icons_flutter/lucide_icons.dart';")
content = content.replace("String customIcon = AppTheme.habitIcons.first;", "IconData customIcon = LucideIcons.lineChart300;")
content = content.replace("final selectedIcon = await Navigator.push<String>(", "final selectedIcon = await Navigator.push<IconData>(")

old_svg = '''                                                child: SvgPicture.asset(
                                                  'assets/icons/\_dark.svg',
                                                  colorFilter: ColorFilter.mode(isDark ? Colors.white : Colors.black, BlendMode.srcIn),
                                                ),'''
new_icon = '''                                                child: Icon(customIcon, color: isDark ? Colors.white : Colors.black),'''
content = content.replace(old_svg, new_icon)

with open('lib/screens/habit/add_habit_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)

print('Reverted add_habit_screen.dart')
