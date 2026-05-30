import 'package:flutter/material.dart';

class AvatarData {
  AvatarData._();

  static const List<String> avatarIds = [
    'a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a9',
  ];

  static const String defaultAvatar = 'a1';

  static String getAssetPath(String id) => 'assets/avatars/$id.png';

  static const Map<String, Color> _colors = {
    'a1': Color(0xFF1A3A5C),
    'a2': Color(0xFF1E4D6E),
    'a3': Color(0xFF1B3D6F),
    'a4': Color(0xFF244E7A),
    'a5': Color(0xFF2A5F8F),
    'a6': Color(0xFF1C4B6D),
    'a7': Color(0xFF1F5276),
    'a8': Color(0xFF234A6A),
    'a9': Color(0xFF2B5E8E),
  };

  static Color getColor(String id) => _colors[id] ?? const Color(0xFF1A1A2E);
}
