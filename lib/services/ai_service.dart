import 'dart:convert';

import 'package:mobile/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AIService {
  AIService._internal();
  static final AIService instance = AIService._internal();

  final List<Map<String, dynamic>> _history = [];
  bool _inited = false;

  Future<void> init() async {
    if (_inited) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('ai_history');
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _history.clear();
        for (final item in decoded) {
          if (item is Map) _history.add(Map<String, dynamic>.from(item));
        }
      } catch (_) {}
    }
    _inited = true;
  }

  List<Map<String, dynamic>> getHistory() => List.unmodifiable(_history);

  Future<String> sendMessage(String prompt) async {
    _history.add({'isUser': true, 'text': prompt});
    final reply = await ApiService.instance.aiChat(prompt);
    _history.add({'isUser': false, 'text': reply});
    _save();
    return reply;
  }

  void clearHistory() => _history.clear();

  Future<void> clearAndSave() async {
    _history.clear();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ai_history', jsonEncode(_history));
    } catch (_) {}
  }
}
