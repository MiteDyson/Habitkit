import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_selector/file_selector.dart';
import '../../state/habit_provider.dart';
import '../../widgets/themed_card.dart';

class DataTransferScreen extends StatefulWidget {
  const DataTransferScreen({super.key});

  @override
  State<DataTransferScreen> createState() => _DataTransferScreenState();
}

class _DataTransferScreenState extends State<DataTransferScreen> {
  void _exportData() async {
    final provider = context.read<HabitProvider>();
    final jsonString = provider.exportData();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = 'habitkit_export_$timestamp.json';

    // Desktop / Web: use native save dialog
    if (kIsWeb || !Platform.isAndroid) {
      try {
        final FileSaveLocation? result = await getSaveLocation(
          suggestedName: fileName,
        );
        if (result == null) return;

        final Uint8List fileData = Uint8List.fromList(utf8.encode(jsonString));
        final XFile textFile = XFile.fromData(
          fileData,
          mimeType: 'application/json',
          name: fileName,
        );
        await textFile.saveTo(result.path);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data exported to JSON file!')),
        );
        return;
      } on UnimplementedError {
        // Fall through to Android fallback below
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
        return;
      }
    }

    // Android fallback: save directly to Downloads folder, with Clipboard option
    try {
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (await downloadsDir.exists()) {
        final outFile = File('${downloadsDir.path}/$fileName');
        await outFile.writeAsString(jsonString, flush: true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to Downloads/$fileName')),
        );
        return;
      }
    } catch (_) {
      // Scoped storage blocked direct write — fall back to clipboard dialog
    }

    await Clipboard.setData(ClipboardData(text: jsonString));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON backup copied to clipboard!'),
      ),
    );
  }

  void _importData() async {
    final provider = context.read<HabitProvider>();
    
    try {
      const XTypeGroup typeGroup = XTypeGroup(
        label: 'json',
        extensions: <String>['json'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);
      if (file == null) return;
      
      final String jsonString = await file.readAsString();
      
      await provider.importData(jsonString);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data imported successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to import data. Invalid JSON file.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF9F9F9),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft300, size: 20, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Data Import/Export',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTransferCard(
                context,
                icon: LucideIcons.fileUp300, // Outward arrow alternative
                title: 'Export',
                description: 'Back up your habits and completions and restore them at a later point.',
                buttonText: 'Export',
                onTap: _exportData,
              ),
              const SizedBox(height: 24),
              _buildTransferCard(
                context,
                icon: LucideIcons.download300, // Inward arrow alternative
                title: 'Import',
                description: 'Switched your phone? Restore previously exported data and continue your journey.',
                buttonText: 'Import',
                onTap: _importData,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransferCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ThemedCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: isDark ? Colors.white : Colors.black,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 120,
            height: 44,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFa855f7),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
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
}
