import 'package:flutter/material.dart';

/// Memetakan kunci ikon kategori (`activity_categories.icon`) ke ikon Flutter.
///
/// Disimpan sebagai kunci teks di database supaya tidak bergantung pada
/// codepoint yang bisa berubah saat tree-shaking ikon.
IconData iconForActivity(String iconKey) {
  return switch (iconKey) {
    'gym' => Icons.fitness_center,
    'run' => Icons.directions_run,
    'yoga' => Icons.self_improvement,
    'sports' => Icons.sports_handball,
    'study' => Icons.school,
    'book' => Icons.menu_book,
    'laptop' => Icons.laptop,
    'write' => Icons.edit_note,
    'sleep' => Icons.bedtime,
    'water' => Icons.water_drop,
    'food' => Icons.restaurant,
    'walk' => Icons.directions_walk,
    'network' => Icons.handshake,
    'presentation' => Icons.co_present,
    'family' => Icons.family_restroom,
    'group' => Icons.groups,
    'savings' => Icons.savings,
    'receipt' => Icons.receipt_long,
    'invest' => Icons.trending_up,
    'cart' => Icons.shopping_cart,
    _ => Icons.star,
  };
}
