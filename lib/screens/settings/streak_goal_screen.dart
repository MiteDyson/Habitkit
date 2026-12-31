import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../models/habit.dart';
import '../../widgets/themed_card.dart';

class StreakGoalScreen extends StatefulWidget {
  final HabitInterval initialInterval;
  final int initialGoalCount;

  const StreakGoalScreen({
    super.key,
    required this.initialInterval,
    required this.initialGoalCount,
  });

  @override
  State<StreakGoalScreen> createState() => _StreakGoalScreenState();
}

class _StreakGoalScreenState extends State<StreakGoalScreen> {
  late HabitInterval _interval;
  late int _goalCount;

  @override
  void initState() {
    super.initState();
    _interval = widget.initialInterval;
    _goalCount = widget.initialGoalCount;
  }

  void _onSave() {
    Navigator.pop(context, {
      'interval': _interval,
      'goalCount': _goalCount,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _onSave,
                    child: Icon(
                      LucideIcons.chevronLeft300,
                      size: 20,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Streak Goal',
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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Interval',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ThemedCard(
                    color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        _buildIntervalOption('None', HabitInterval.none),
                        _divider(isDark),
                        _buildIntervalOption('Daily', HabitInterval.daily),
                        _divider(isDark),
                        _buildIntervalOption('Week', HabitInterval.weekly),
                        _divider(isDark),
                        _buildIntervalOption('Month', HabitInterval.monthly),
                      ],
                    ),
                  ),
                  if (_interval != HabitInterval.none && _interval != HabitInterval.daily) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Completions Per Interval',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ThemedCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$_goalCount ',
                                        style: TextStyle(
                                          color: isDark ? Colors.white : Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' /  ${_getIntervalString()}',
                                        style: TextStyle(
                                          color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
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
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 48,
                          child: ThemedCard(
                            color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (_goalCount > 1) {
                                      setState(() => _goalCount--);
                                    }
                                  },
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    color: Colors.transparent,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      LucideIcons.minus300,
                                      color: isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 48,
                                  color: isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    int maxLimit = _interval == HabitInterval.weekly ? 7 : (_interval == HabitInterval.monthly ? 31 : 100);
                                    if (_goalCount < maxLimit) {
                                      setState(() => _goalCount++);
                                    }
                                  },
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    color: Colors.transparent,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      LucideIcons.plus300,
                                      color: isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getIntervalString() {
    switch (_interval) {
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

  Widget _buildIntervalOption(String title, HabitInterval value) {
    final isSelected = _interval == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        setState(() {
          _interval = value;
          if (_interval == HabitInterval.daily || _interval == HabitInterval.none) {
            _goalCount = 1;
          } else if (_interval == HabitInterval.weekly && _goalCount > 7) {
            _goalCount = 7;
          } else if (_interval == HabitInterval.monthly && _goalCount > 31) {
            _goalCount = 31;
          }
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            if (isSelected)
              const Icon(
                LucideIcons.check300,
                color: Color(0xFFa855f7), // Purple accent
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE),
    );
  }
}
