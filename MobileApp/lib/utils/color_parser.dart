import 'package:flutter/material.dart';

class ColorParser {
  static List<Color> colorListFromJson(List<dynamic> colors) {
    return colors
        .map((e) => colorFromHex(e.toString()))
        .whereType<Color>()
        .toList();
  }

  static List<String> colorListToJson(List<Color> colors) {
    return colors.map(colorToHex).toList();
  }

  static Color? colorFromHex(String? hexString) {
    if (hexString == null) {
      return null;
    }
    final normalized = hexString.trim();
    if (normalized.isEmpty ||
        normalized.toLowerCase() == 'transparent' ||
        !normalized.toLowerCase().startsWith('#')) {
      return Colors.transparent;
    }

    String hex = normalized.replaceAll('#', '');
    // Accept only RGB (6) or ARGB (8) hex values.
    final isHex = RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex);
    if (!isHex) {
      return null;
    }
    if (hex.length == 6) {
      hex = 'FF$hex';
    } else if (hex.length != 8) {
      return null;
    }
    final hexValue = int.parse(hex, radix: 16);

    return Color(hexValue);
  }

  static String colorToHex(Color? color) {
    if (color == null) {
      return 'transparent';
    }
    final alpha = color.a * 255;
    final red = color.r * 255;
    final green = color.g * 255;
    final blue = color.b * 255;
    return '#${alpha.toInt().toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${red.toInt().toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${green.toInt().toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${blue.toInt().toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }
}
