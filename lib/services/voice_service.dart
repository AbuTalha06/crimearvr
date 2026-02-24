import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class VoiceService {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  Future<bool> initialize() async {
    final available = await _speechToText.initialize();
    await _tts.setLanguage('hi-IN');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.0);
    return available;
  }

  Future<void> startListening({
    required void Function(SpeechRecognitionResult result) onResult,
  }) async {
    await _speechToText.listen(
      localeId: 'hi_IN',
      onResult: onResult,
      partialResults: true,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 4),
    );
  }

  Future<void> stopListening() => _speechToText.stop();

  bool get isListening => _speechToText.isListening;

  Future<void> speak(String text) => _tts.speak(text);
}
