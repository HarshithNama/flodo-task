import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists a task draft so that text is restored when the user returns to the
/// creation screen after navigating away or backgrounding the app.
class DraftService {
  DraftService._();
  static final DraftService instance = DraftService._();

  static const _key = 'task_creation_draft';

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(draft));
  }

  Future<Map<String, dynamic>?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
