import 'package:flutter/material.dart';

class CategoryDesign {
  final List<Color> gradientColors;
  final Color shadowColor;
  final IconData icon;

  const CategoryDesign({
    required this.gradientColors,
    required this.shadowColor,
    required this.icon,
  });
}

/// Maps a Fake Store category string to a representative visual style
/// containing custom colors, shadows, and icons.
CategoryDesign designForCategory(String category) {
  final String key = category.toLowerCase();
  final IconData icon;
  if (key == 'all') {
    icon = Icons.apps_rounded;
  } else if (key.contains('electronic')) {
    icon = Icons.devices_other_rounded;
  } else if (key.contains('jewel')) {
    icon = Icons.diamond_rounded;
  } else if (key.contains("men's clothing") || key == "men's clothing") {
    icon = Icons.man_rounded;
  } else if (key.contains("women's clothing")) {
    icon = Icons.woman_rounded;
  } else if (key.contains('cloth')) {
    icon = Icons.checkroom_rounded;
  } else {
    icon = Icons.sell_rounded;
  }

  // Keep colors same as 'ALL' (purple gradient and shadow) for all selected categories
  return CategoryDesign(
    gradientColors: const <Color>[Color(0xFF6D5BD0), Color(0xFF9F8FFF)],
    shadowColor: const Color(0xFF8B7CF6),
    icon: icon,
  );
}

/// Maps a Fake Store category string to a representative icon.
/// Maintained for backwards compatibility.
IconData iconForCategory(String category) {
  return designForCategory(category).icon;
}
