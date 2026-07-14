import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class VoiceAssistant {
  VoiceAssistant._internal();
  static final VoiceAssistant instance = VoiceAssistant._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _available = false;

  Future<bool> init() async {
    try {
      _available = await _speech.initialize(onStatus: (s) {}, onError: (e) {});
      await _tts.setSharedInstance(true);
      return _available;
    } catch (_) {
      _available = false;
      return false;
    }
  }

  bool get isAvailable => _available;

  Future<void> startListening(ValueChanged<String> onResult) async {
    if (!_available) {
      final ok = await init();
      if (!ok) throw Exception('Speech recognition not available');
    }
    _speech.listen(onResult: (result) {
      if (result.finalResult) onResult(result.recognizedWords);
    });
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  /// Gracefully release resources (stop listening/speaking). Call on app shutdown.
  Future<void> dispose() async {
    try {
      await _speech.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
