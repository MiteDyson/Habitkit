import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';

class ReminderScreen extends StatefulWidget {
  final Set<int> initialDays;
  final TimeOfDay initialTime;

  const ReminderScreen({
    super.key,
    required this.initialDays,
    required this.initialTime,
  });

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late Set<int> _selectedDays;
  late TimeOfDay _selectedTime;

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _selectedDays = Set.from(widget.initialDays);
    _selectedTime = widget.initialTime;
  }

  void _save() {
    Navigator.pop(context, {
      'days': _selectedDays,
      'time': _selectedTime,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allSelected = _selectedDays.length == 7;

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
                    'Reminder',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _save,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: AppTheme.purple,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Days section — first per reference
                    Text(
                      'Days',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Day chips in one row
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: List.generate(7, (index) {
                          final dayIndex = index + 1;
                          final isSelected = _selectedDays.contains(dayIndex);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedDays.remove(dayIndex);
                                } else {
                                  _selectedDays.add(dayIndex);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ThemedCard(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                color: isSelected
                                    ? AppTheme.purple
                                    : isDark
                                        ? const Color(0xFF1a1a1a)
                                        : const Color(0xFFE8E8E8),
                                borderRadius: BorderRadius.circular(12),
                                child: Text(
                                  _dayLabels[index],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : isDark
                                            ? Colors.white70
                                            : Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Select all / Deselect all
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            if (allSelected) {
                              _selectedDays.clear();
                            } else {
                              _selectedDays = {1, 2, 3, 4, 5, 6, 7};
                            }
                          });
                        },
                        child: Text(
                          allSelected ? 'Deselect all' : 'Select all',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.purple,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Time section — second per reference
                    Text(
                      'Time',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: isDark
                                    ? const ColorScheme.dark(primary: AppTheme.purple, surface: Color(0xFF1a1a1a))
                                    : const ColorScheme.light(primary: AppTheme.purple, surface: Colors.white),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (time != null) {
                          setState(() => _selectedTime = time);
                        }
                      },
                      child: ThemedCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        color: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedTime.format(context),
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            Icon(
                              LucideIcons.clock300,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ],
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
    );
  }
}
