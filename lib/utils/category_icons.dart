import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final Map<String, IconData> categoryIcons = {
  'art': LucideIcons.palette300,
  'discipline': LucideIcons.brain300,
  'finances': LucideIcons.circleDollarSign300,
  'fitness': LucideIcons.dumbbell300,
  'goals': LucideIcons.target300,
  'health': LucideIcons.heart300,
  'nutrition': LucideIcons.utensils300,
  'social': LucideIcons.users300,
  'study': LucideIcons.graduationCap300,
  'work': LucideIcons.briefcase300,
  'other': LucideIcons.layoutGrid300,
  'morning': LucideIcons.sun300,
  'day': LucideIcons.sunset300,
  'evening': LucideIcons.moon300,
};

IconData getCategoryIcon(String category) {
  return categoryIcons[category.toLowerCase()] ?? LucideIcons.tag300;
}
