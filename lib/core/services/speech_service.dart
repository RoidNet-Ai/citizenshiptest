import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// On-device speech recognition for the voice-graded mock interview.
/// The real naturalization interview is conducted in English, so
/// recognition always runs en-US regardless of the UI language.
/// Test/desktop platforms have no recognizer: [isAvailable] is false and
/// every call no-ops, so the self-grade flow stays intact.
class SpeechService {
  SpeechService();

  final SpeechToText _stt = SpeechToText();
  bool _available = false;
  bool _listening = false;
  String _lastTranscript = '';

  static bool get _isTest =>
      kIsWeb || Platform.environment.containsKey('FLUTTER_TEST');

  bool get isAvailable => _available;
  bool get isListening => _listening;
  String get lastTranscript => _lastTranscript;

  /// Initializes the recognizer and requests the microphone permission.
  /// Returns false (never throws) when unavailable or denied.
  Future<bool> ensureReady() async {
    if (_isTest) return false;
    if (_available) return true;
    try {
      _available = await _stt.initialize(
        onError: (_) => _listening = false,
        onStatus: (status) {
          if (status == 'notListening') _listening = false;
        },
      );
    } on MissingPluginException {
      _available = false;
    } catch (_) {
      _available = false;
    }
    return _available;
  }

  /// Starts listening; [onPartial] fires with live transcript updates.
  Future<bool> start({required void Function(String text) onPartial}) async {
    if (!await ensureReady()) return false;
    _lastTranscript = '';
    try {
      _listening = true;
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: 'en_US',
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
        onResult: (r) {
          _lastTranscript = r.recognizedWords;
          onPartial(r.recognizedWords);
        },
      );
      return true;
    } on MissingPluginException {
      _listening = false;
      return false;
    } catch (_) {
      _listening = false;
      return false;
    }
  }

  /// Stops listening and returns the final transcript.
  Future<String> stop() async {
    try {
      await _stt.stop();
    } on MissingPluginException {
      // No recognizer on this platform.
    } catch (_) {}
    _listening = false;
    return _lastTranscript;
  }

  Future<void> cancel() async {
    try {
      await _stt.cancel();
    } on MissingPluginException {
      // No recognizer on this platform.
    } catch (_) {}
    _listening = false;
    _lastTranscript = '';
  }
}

final speechProvider = Provider<SpeechService>((ref) => SpeechService());
