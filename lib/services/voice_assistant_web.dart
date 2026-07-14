import 'package:flutter/foundation.dart';

class VoiceAssistant {
  VoiceAssistant._internal();
  static final VoiceAssistant instance = VoiceAssistant._internal();

  bool _available = false;

  Future<bool> init() async {
    _available = true;
    return _available;
  }

  bool get isAvailable => _available;

  Future<void> startListening(ValueChanged<String> onResult) async {
    throw UnsupportedError('Speech recognition is not supported on Flutter web in this app.');
  }

  Future<void> stopListening() async {
    return;
  }

  Future<void> speak(String text) async {
    throw UnsupportedError('Text-to-speech is not supported on Flutter web in this app.');
  }

  Future<void> stopSpeaking() async {
    return;
  }

  Future<void> dispose() async {}
}
