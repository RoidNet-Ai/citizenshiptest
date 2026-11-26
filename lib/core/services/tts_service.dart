import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Read-aloud for the oral test: the real interview is spoken, so every
/// question and its official answers can be listened to.
class TtsService {
  TtsService() {
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.45);
    _tts.setPitch(1.0);
  }

  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  bool get speaking => _speaking;

  Future<void> setRate(double rate) => _tts.setSpeechRate(rate);

  Future<void> speak(String text, {void Function()? onDone}) async {
    await _tts.stop();
    _speaking = true;
    _tts.setCompletionHandler(() {
      _speaking = false;
      onDone?.call();
    });
    _tts.setCancelHandler(() {
      _speaking = false;
    });
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
    _speaking = false;
  }
}

final ttsProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  ref.onDispose(tts.stop);
  return tts;
});
