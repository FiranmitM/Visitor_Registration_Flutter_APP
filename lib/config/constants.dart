import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'NIVRS';
  static const String appFullName = 'National ID Visitor Registration System';
  static const String companyName = 'Innovii Digital Services PLC';
  // Use 10.0.2.2 for Android emulator, or your computer's local IP for physical devices
  // Current computer IP: 192.168.137.145
  static const String baseUrl = 'http://192.168.137.145:8787';
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
}

class AppColors {
  static const Color deepNavy = Color(0xFF0B1D2A);
  static const Color gold = Color(0xFFFFD700);
  static const Color teal = Color(0xFF00E0FF);
  static const Color darkSurface = Color(0xFF0D1720);
  static const Color glassDark = Color(0x99131E2B);
}

class RoleLabels {
  static const Map<String, String> labels = {
    'super_admin': 'Super Admin',
    'manager': 'Manager',
    'security': 'Security',
    'network': 'Network',
    'waiter': 'Waiter',
  };
}

class IDTypes {
  static const List<String> options = ['Kebele ID', 'Passport', 'Fayida Digital ID'];
}

class CustomerTypes {
  static const List<String> options = ['Hotel', 'Governmental', 'External Country'];
}

class HotelDurations {
  static const List<String> options = ['Daily', 'Weekly', 'Monthly'];
}

class GovernmentRegions {
  static const List<String> options = [
    'Addis Ababa', 'Diredewa', 'Oromia', 'Amhara',
    'Tigray', 'Somali', 'SNNP', 'Others',
  ];
}

class SignupRoles {
  static const List<String> roles = ['manager', 'security', 'network', 'waiter'];
}

const List<String> emojis = [
  '😀', '😂', '😊', '😍', '🤣', '❤️', '🔥', '👍', '🎉', '🤔',
  '😢', '😎', '💯', '⭐', '🍕', '🎵', '📱', '💻', '🚀', '✨',
  '💡', '📚', '🏆', '🎯',
];
