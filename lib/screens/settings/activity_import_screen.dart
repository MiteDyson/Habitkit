import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../models/habit.dart';
import '../../state/habit_provider.dart';
import '../../widgets/themed_card.dart';

/// Activity types that can be extracted from a Strava screenshot.
/// Each type has a human-readable label and emoji for the saved note.
enum ActivityType {
  walk('Walk', '🚶'),
  run('Run', '🏃'),
  ride('Ride', '🚴'),
  hike('Hike', '🥾'),
  swim('Swim', '🏊'),
  other('Other', '⚡');

  final String label;
  final String emoji;
  const ActivityType(this.label, this.emoji);
}

/// Screen that lets users import a Strava activity by selecting a screenshot
/// from their gallery, manually entering activity details, choosing a habit
/// to mark complete, and confirming the import.
///
/// Phase 1: Manual entry only. OCR pre-fill is added in Phase 2.
class ActivityImportScreen extends StatefulWidget {
  const ActivityImportScreen({super.key});

  @override
  State<ActivityImportScreen> createState() => _ActivityImportScreenState();
}

class _ActivityImportScreenState extends State<ActivityImportScreen> {
  /// Image picker instance for gallery selection.
  final ImagePicker _picker = ImagePicker();

  /// The selected image file from the gallery (null until picked).
  File? _selectedImage;

  /// Text controller for the distance field (in km).
  final _distanceController = TextEditingController();

  /// Text controller for the duration field (free-form, e.g. "45:30").
  final _durationController = TextEditingController();

  /// Currently selected activity type (defaults to Walk).
  ActivityType _activityType = ActivityType.walk;

  /// Date of the activity (defaults to today).
  DateTime _activityDate = DateTime.now();

  /// ID of the habit selected for completion marking (null until chosen).
  String? _selectedHabitId;

  /// Guards the confirm button to prevent double-taps.
  bool _isImporting = false;

  @override
  void dispose() {
    _distanceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  /// Opens the device gallery to select an activity screenshot.
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  /// Opens a date picker constrained to past dates (activities can't be in the future).
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _activityDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _activityDate = picked);
    }
  }

  /// Builds a formatted activity summary string to append to the habit's note.
  /// Only includes fields that the user actually filled in.
  String _generateActivitySummary() {
    final distanceStr = _distanceController.text.trim();
    final durationStr = _durationController.text.trim();
    final dateStr = DateFormat('MMM d, yyyy').format(_activityDate);

    final lines = <String>[
      '${_activityType.emoji} ${_activityType.label} Activity',
    ];

    if (distanceStr.isNotEmpty) {
      lines.add('📏 Distance: $distanceStr km');
    }
    if (durationStr.isNotEmpty) {
      lines.add('⏱️ Duration: $durationStr');
    }
    lines.add('📅 $dateStr');

    return lines.join('\n');
  }

  /// Validates inputs and confirms the activity import.
  /// Appends the summary to the selected habit's note and marks it complete.
  Future<void> _confirmImport() async {
    // Require a habit selection before importing
    if (_selectedHabitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a habit to mark complete.')),
      );
      return;
    }

    setState(() => _isImporting = true);

    try {
      final provider = context.read<HabitProvider>();
      final summary = _generateActivitySummary();

      // Append the activity summary to the habit's note for this date.
      // This is additive — it never overwrites existing user notes.
      provider.appendActivityNote(_selectedHabitId!, _activityDate, summary);

      // Mark the habit complete regardless of goal count.
      provider.markCompleteForActivityImport(_selectedHabitId!, _activityDate);

      if (!mounted) return;

      // Success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_activityType.label} imported and habit marked complete!',
          ),
          backgroundColor: const Color(0xFF22c55e),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isImporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<HabitProvider>();
    final habits = provider.habits;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF9F9F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(
            LucideIcons.arrowLeft300,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Import Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Image Selection Area ───
              GestureDetector(
                onTap: _pickImage,
                child: ThemedCard(
                  color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: _selectedImage != null
                      ? _buildImagePreview(isDark)
                      : _buildImagePlaceholder(isDark),
                ),
              ),
              const SizedBox(height: 20),

              // ─── Activity Details Card ───
              _buildSectionLabel('ACTIVITY DETAILS', isDark),
              const SizedBox(height: 8),
              ThemedCard(
                color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Activity type dropdown
                      _buildFieldRow(
                        context,
                        label: 'Type',
                        icon: LucideIcons.activity300,
                        child: _buildActivityTypeDropdown(isDark),
                      ),
                      const SizedBox(height: 14),

                      // Distance text field
                      _buildFieldRow(
                        context,
                        label: 'Distance',
                        icon: LucideIcons.mapPin300,
                        child: _buildDistanceField(isDark),
                      ),
                      const SizedBox(height: 14),

                      // Duration text field
                      _buildFieldRow(
                        context,
                        label: 'Duration',
                        icon: LucideIcons.clock300,
                        child: _buildDurationField(isDark),
                      ),
                      const SizedBox(height: 14),

                      // Date picker
                      _buildFieldRow(
                        context,
                        label: 'Date',
                        icon: LucideIcons.calendar300,
                        child: _buildDatePicker(isDark),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ─── Habit Selector ───
              _buildSectionLabel('MARK HABIT COMPLETE', isDark),
              const SizedBox(height: 8),
              ThemedCard(
                color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select the habit this activity belongs to',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFFaaaaaa)
                              : const Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (habits.isEmpty)
                        Text(
                          'No habits found. Create a habit first.',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? const Color(0xFF666666)
                                : const Color(0xFF999999),
                          ),
                        )
                      else
                        ...habits.map(
                          (habit) => _buildHabitOption(context, habit),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Confirm Button ───
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isImporting ? null : _confirmImport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFa855f7),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    disabledBackgroundColor:
                        const Color(0xFFa855f7).withValues(alpha: 0.4),
                  ),
                  child: _isImporting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Confirm Import',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Private builder methods for cleaner build()
  // ─────────────────────────────────────────────

  /// Shows the picked image with a "Change" overlay button.
  Widget _buildImagePreview(bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.file(
            _selectedImage!,
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,
          ),
          // Semi-transparent "Change" pill in top-right corner
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.refreshCcw300,
                      color: Colors.white, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'Change',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Empty-state placeholder prompting the user to pick an image.
  Widget _buildImagePlaceholder(bool isDark) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Purple icon container
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFa855f7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                LucideIcons.image300,
                color: Color(0xFFa855f7),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Activity Screenshot',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose a Strava activity screenshot\nfrom your gallery',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? const Color(0xFFaaaaaa)
                    : const Color(0xFF666666),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Small uppercase section label matching the app's design language.
  Widget _buildSectionLabel(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
      ),
    );
  }

  /// Activity type dropdown styled to match the form fields.
  Widget _buildActivityTypeDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ActivityType>(
          value: _activityType,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF2a2a2a) : Colors.white,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          items: ActivityType.values.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text('${type.emoji}  ${type.label}'),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) setState(() => _activityType = value);
          },
        ),
      ),
    );
  }

  /// Distance text field with "km" suffix.
  Widget _buildDistanceField(bool isDark) {
    return TextField(
      controller: _distanceController,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true),
      style: TextStyle(
        fontSize: 14,
        color: isDark ? Colors.white : Colors.black,
      ),
      decoration: InputDecoration(
        hintText: 'e.g. 5.2',
        suffixText: 'km',
        suffixStyle: TextStyle(
          color: isDark ? const Color(0xFF888888) : const Color(0xFF999999),
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF555555) : const Color(0xFFaaaaaa),
          fontSize: 14,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  /// Duration text field (free-form, e.g. "1h 30m" or "45:30").
  Widget _buildDurationField(bool isDark) {
    return TextField(
      controller: _durationController,
      keyboardType: TextInputType.text,
      style: TextStyle(
        fontSize: 14,
        color: isDark ? Colors.white : Colors.black,
      ),
      decoration: InputDecoration(
        hintText: 'e.g. 45:30',
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF555555) : const Color(0xFFaaaaaa),
          fontSize: 14,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  /// Tappable date display that opens the system date picker.
  Widget _buildDatePicker(bool isDark) {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('MMM d, yyyy').format(_activityDate),
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronDown300,
              size: 16,
              color: isDark
                  ? const Color(0xFF888888)
                  : const Color(0xFF999999),
            ),
          ],
        ),
      ),
    );
  }

  /// A labeled form field row: icon + label above, then the input widget below.
  Widget _buildFieldRow(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon,
                size: 14,
                color: isDark
                    ? const Color(0xFF888888)
                    : const Color(0xFF999999)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? const Color(0xFF888888)
                    : const Color(0xFF999999),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  /// Selectable habit row. Highlights with the habit's own color when selected.
  Widget _buildHabitOption(BuildContext context, Habit habit) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _selectedHabitId == habit.id;

    return GestureDetector(
      onTap: () => setState(() => _selectedHabitId = habit.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? habit.color.withValues(alpha: 0.15)
              : (isDark
                  ? const Color(0xFF2a2a2a)
                  : const Color(0xFFF5F5F5)),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: habit.color, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            // Habit icon chip
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: habit.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(habit.iconData, size: 16, color: habit.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                habit.name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            // Checkmark when selected
            if (isSelected)
              Icon(LucideIcons.checkCircle300, size: 18, color: habit.color),
          ],
        ),
      ),
    );
  }
}
