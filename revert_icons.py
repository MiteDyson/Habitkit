import os

def replace_in_file(path, old, new):
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    content = content.replace(old, new)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

# 1. Habit Card
replace_in_file('lib/widgets/habit_card.dart', 
'''import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';''',
'''import 'package:lucide_icons_flutter/lucide_icons.dart';''')

replace_in_file('lib/widgets/habit_card.dart',
'''                              SvgPicture.asset(
                                'assets/icons/\_dark.svg',
                                width: 22,
                                height: 22,
                                colorFilter: ColorFilter.mode(habit.color, BlendMode.srcIn),
                              )''',
'''                              Icon(habit.iconData, color: habit.color, size: 22)''')


# 2. Archived Habits Screen
replace_in_file('lib/screens/habit/archived_habits_screen.dart',
'''import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';''',
'''import 'package:lucide_icons_flutter/lucide_icons.dart';''')

replace_in_file('lib/screens/habit/archived_habits_screen.dart',
'''                            child: SvgPicture.asset(
                              'assets/icons/\_dark.svg',
                              width: 24,
                              height: 24,
                              colorFilter: ColorFilter.mode(habit.color, BlendMode.srcIn),
                            ),''',
'''                            child: Icon(habit.iconData, color: habit.color, size: 24),''')


# 3. Reorder Habits Screen
replace_in_file('lib/screens/habit/reorder_habits_screen.dart',
'''import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';''',
'''import 'package:lucide_icons_flutter/lucide_icons.dart';''')

replace_in_file('lib/screens/habit/reorder_habits_screen.dart',
'''                              child: SvgPicture.asset(
                                'assets/icons/\_dark.svg',
                                width: 18,
                                height: 18,
                                colorFilter: ColorFilter.mode(habit.color, BlendMode.srcIn),
                              ),''',
'''                              child: Icon(
                                habit.iconData,
                                size: 18,
                                color: habit.color,
                              ),''')

# 4. Stats Screen
replace_in_file('lib/screens/stats/stats_screen.dart',
'''import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';''',
'''import 'package:lucide_icons_flutter/lucide_icons.dart';''')

replace_in_file('lib/screens/stats/stats_screen.dart',
'''                              SvgPicture.asset(
                                'assets/icons/\_dark.svg',
                                width: 12,
                                height: 12,
                                colorFilter: ColorFilter.mode(habit.color, BlendMode.srcIn),
                              ),''',
'''                              Icon(habit.iconData,
                                  size: 12, color: habit.color),''')

# 5. Day Detail Sheet
replace_in_file('lib/widgets/day_detail_sheet.dart',
'''import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';''',
'''import 'package:lucide_icons_flutter/lucide_icons.dart';''')

replace_in_file('lib/widgets/day_detail_sheet.dart',
'''                child: SvgPicture.asset(
                  'assets/icons/\_dark.svg',
                  width: 14,
                  height: 14,
                  colorFilter: ColorFilter.mode(widget.habit.color, BlendMode.srcIn),
                ),''',
'''                child: Icon(widget.habit.iconData,
                    size: 14, color: widget.habit.color),''')

print('Reverted standard UI files.')
