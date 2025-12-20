import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'note.dart';

class LocalStorageService {
  static const _notesKey = 'notes_json';
  static const _darkModeKey = 'is_dark_mode';

  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final list = notes.map((n) => n.toMap()).toList();
    final jsonStr = jsonEncode(list);
    await prefs.setString(_notesKey, jsonStr);
  }

  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_notesKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final decoded = jsonDecode(jsonStr) as List<dynamic>;
      final List<Note> result = [];
      for (final e in decoded) {
        try {
          if (e is Map) {
            result.add(Note.fromMap(Map<String, dynamic>.from(e)));
          } else if (e is String) {
            final m = jsonDecode(e) as Map<String, dynamic>;
            result.add(Note.fromMap(m));
          }
        } catch (_) {
          // ignore malformed item and continue
          continue;
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  static Future<bool?> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey);
  }
}
