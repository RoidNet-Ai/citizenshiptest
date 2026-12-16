import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../store/app_store.dart';

/// Pure voice selection, unit-tested headless: engine voice lists are only
/// available on-device. [voices] are flutter_tts getVoices maps
/// ({name, locale}). Prefers an en voice whose name marks [gender]
/// ('female'/'male'), then well-known gendered names, then any en-US voice.
Map<String, String>? pickVoice(List<dynamic> voices, String gender) {
  const femaleNames = [
    'samantha',
    'victoria',
    'karen',
    'moira',
    'tessa',
    'zira',
    'susan',
    'allison',
    'ava',
  ];
  const maleNames = [
    'alex',
    'daniel',
    'fred',
    'tom',
    'aaron',
    'arthur',
    'gordon',
    'david',
    'james',
  ];
  final en = voices
      .whereType<Map>()
      .map((v) => v.map((k, val) => MapEntry('$k', '$val')))
      .where((v) => (v['locale'] ?? '').toLowerCase().startsWith('en'))
      .toList();
  if (en.isEmpty) return null;
  final token = gender.toLowerCase();
  // 'female' contains 'male': never let one gender's token match the other.
  final other = token == 'male' ? 'female' : 'male';
  final names = token == 'male' ? maleNames : femaleNames;
  for (final v in en) {
    final name = (v['name'] ?? '').toLowerCase();
    if (name.contains(token) && !name.contains(other)) {
      return {'name': v['name']!, 'locale': v['locale']!};
    }
  }
  for (final v in en) {
    final name = (v['name'] ?? '').toLowerCase();
    if (names.any(name.contains)) {
      return {'name': v['name']!, 'locale': v['locale']!};
    }
  }
  // Android marks gender in ids like en-us-x-sfb#female_2-local.
  final neutral = en
      .where((v) => !(v['name'] ?? '').toLowerCase().contains(other))
      .toList();
  final pool = neutral.isEmpty ? en : neutral;
  pool.sort(
    (a, b) =>
        (a['locale'] == 'en-US' ? 0 : 1) - (b['locale'] == 'en-US' ? 0 : 1),
  );
  final v = pool.first;
  return {'name': v['name']!, 'locale': v['locale']!};
}

/// Read-aloud for the oral test: the real interview is spoken, so every
/// question and its official answers can be listened to.
class TtsService {
  TtsService() {
    _ignoreMissing(_tts.setLanguage('en-US'));
    _ignoreMissing(_tts.setSpeechRate(0.45));
    _ignoreMissing(_tts.setPitch(1.0));
  }

  String voiceGender = 'female';

  /// Applies the user's read-aloud voice preference. Engine voice lists
  /// exist only on-device; with no matching voice we leave the default.
  Future<void> applyVoiceGender(String gender) async {
    voiceGender = gender;
    try {
      final voices = await _tts.getVoices as List<dynamic>? ?? [];
      final pick = pickVoice(voices, gender);
      if (pick != null) {
        _ignoreMissing(_tts.setVoice(pick));
      }
    } on MissingPluginException {
      // No TTS engine on this platform.
    }
  }

  // Desktop/test platforms have no TTS engine; read-aloud just no-ops there.
  void _ignoreMissing(Future<dynamic> f) {
    f.catchError((Object e) {
      if (e is! MissingPluginException) throw e;
    });
  }

  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  bool get speaking => _speaking;

  Future<void> setRate(double rate) async =>
      _ignoreMissing(_tts.setSpeechRate(rate));

  Future<void> speak(String text, {void Function()? onDone}) async {
    try {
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
    } on MissingPluginException {
      // No TTS engine on this platform; read-aloud just no-ops.
      _speaking = false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } on MissingPluginException {
      // No engine on this platform.
    }
    _speaking = false;
  }
}

final ttsProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  // Re-applied whenever the user flips the setting; the service keeps the
  // latest gender even before the engine answers (desktop: never).
  tts.applyVoiceGender(ref.watch(appProvider.select((a) => a.voiceGender)));
  ref.onDispose(tts.stop);
  return tts;
});
