import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_provider.dart';
import 'themed_card.dart';

void showDayDetailSheet(BuildContext context, Habit habit, DateTime date) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      return ChangeNotifierProvider.value(
        value: Provider.of<HabitProvider>(context, listen: false),
        child: _DayDetailSheet(habit: habit, date: date),
      );
    },
  );
}

class _DayDetailSheet extends StatefulWidget {
  final Habit habit;
  final DateTime date;

  const _DayDetailSheet({required this.habit, required this.date});

  @override
  State<_DayDetailSheet> createState() => _DayDetailSheetState();
}

class _DayDetailSheetState extends State<_DayDetailSheet> {
  late TextEditingController _noteController;
  String _suggestionSuffix = '';

  void _onNoteChanged(String text) {
    final autocompleteEnabled = context.read<HabitProvider>().notesAutocomplete;
    if (!autocompleteEnabled || text.isEmpty) {
      if (_suggestionSuffix.isNotEmpty) {
        setState(() => _suggestionSuffix = '');
      }
      return;
    }

    final allNotes = widget.habit.entries.values
        .where((e) => e.note != null && e.note!.trim().isNotEmpty)
        .map((e) => e.note!.trim())
        .toList();

    String? foundSuffix;

    for (var note in allNotes) {
      if (note.toLowerCase().startsWith(text.toLowerCase()) && note.length > text.length) {
        foundSuffix = note.substring(text.length);
        break;
      }
    }

    if (foundSuffix == null) {
      final words = text.split(RegExp(r'\s+'));
      final currentWord = words.isNotEmpty ? words.last : '';
      if (currentWord.isNotEmpty) {
        final dictionary = <String>{
          'and', 'the', 'with', 'this', 'that', 'for', 'you', 'can', 'help', 'me', 
          'asking', 'today', 'tomorrow', 'completed', 'missed', 'did', 'not',
          'good', 'bad', 'workout', 'reading', 'morning', 'night', 'feeling'
        };
        for (var note in allNotes) {
          for (var w in note.split(RegExp(r'\s+'))) {
            if (w.isNotEmpty) dictionary.add(w);
          }
        }
        for (var w in dictionary) {
          if (w.toLowerCase().startsWith(currentWord.toLowerCase()) && w.length > currentWord.length) {
            foundSuffix = w.substring(currentWord.length);
            break;
          }
        }
      }
    }

    setState(() {
      _suggestionSuffix = foundSuffix ?? '';
    });
  }

  void _acceptSuggestion() {
    if (_suggestionSuffix.isNotEmpty) {
      setState(() {
        _noteController.text = '${_noteController.text}$_suggestionSuffix';
        _noteController.selection = TextSelection.fromPosition(TextPosition(offset: _noteController.text.length));
        _suggestionSuffix = '';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final entry = widget.habit.getEntry(widget.date);
    _noteController = TextEditingController(text: entry.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final entry = widget.habit.getEntry(widget.date);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dateLabel =
        '${months[widget.date.month - 1]} ${widget.date.day}, ${widget.date.year}';

    return ThemedCard(
      color: isDark ? const Color(0xFF1c1c1e) : Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF444444),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: widget.habit.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(widget.habit.iconData,
                    size: 14, color: widget.habit.color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.habit.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _statusButton(
                context,
                'Done',
                LucideIcons.check300,
                entry.status == HabitStatus.done,
                () => provider.setDayStatus(
                    widget.habit.id, widget.date, HabitStatus.done),
              ),
              const SizedBox(width: 8),
              _statusButton(
                context,
                'Missed',
                LucideIcons.x300,
                entry.status == HabitStatus.missed,
                () => provider.setDayStatus(
                    widget.habit.id, widget.date, HabitStatus.missed),
              ),

            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 0.5,
            color: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFE0E0E0),
          ),
          const SizedBox(height: 12),
          Text(
            'NOTE',
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFF888888),
              letterSpacing: 0.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          if (entry.note != null && entry.note!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2a2a2a)
                    : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                entry.note!,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? const Color(0xFFcccccc)
                      : const Color(0xFF333333),
                  height: 1.5,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              children: [
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  onChanged: _onNoteChanged,
                  textAlignVertical: TextAlignVertical.top,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: isDark ? const Color(0xFFe0e0e0) : const Color(0xFF333333),
                    height: 1.15,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Add a note for this day...',
                    hintStyle: TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
                if (provider.notesAutocomplete && _suggestionSuffix.isNotEmpty)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            color: Colors.transparent,
                            height: 1.15,
                          ),
                          children: [
                            TextSpan(
                              text: _noteController.text,
                            ),
                            TextSpan(
                              text: _suggestionSuffix,
                              style: const TextStyle(
                                color: Color(0xFF888888),
                              ),
                              recognizer: TapGestureRecognizer()..onTap = _acceptSuggestion,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final note = _noteController.text.trim();
                provider.setDayNote(
                  widget.habit.id,
                  widget.date,
                  note.isEmpty ? null : note,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.habit.color,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Save Note',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isActive,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Light mode: cartoon morphism when active
    // Dark mode: habit color when active
    Color bgColor;
    Color textColor;
    Border? border;
    List<BoxShadow>? boxShadow;
    
    if (isActive) {
      if (isDark) {
        bgColor = widget.habit.color;
        textColor = Colors.white;
      } else {
        bgColor = Colors.white;
        textColor = Colors.black;
        border = Border.all(color: Colors.black, width: 2);
        boxShadow = [
          const BoxShadow(
            color: Colors.black,
            offset: Offset(2, 2),
          ),
        ];
      }
    } else {
      if (isDark) {
        bgColor = const Color(0xFF1a1a1a);
        textColor = const Color(0xFF666666);
        border = Border.all(color: const Color(0xFF333333));
      } else {
        bgColor = const Color(0xFFF0F0F0);
        textColor = const Color(0xFF999999);
      }
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: bgColor,
            border: border,
            boxShadow: boxShadow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
