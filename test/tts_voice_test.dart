// Voice picking for read-aloud: engine voice lists only exist on-device,
// so selection is a pure function tested against representative lists.
import 'package:citizenship_test/core/services/tts_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final android = [
    {'name': 'en-us-x-sfb#female_1-local', 'locale': 'en-US'},
    {'name': 'en-us-x-tpd#male_2-local', 'locale': 'en-US'},
    {'name': 'es-es-x-eee#female_1-local', 'locale': 'es-ES'},
  ];
  final ios = [
    {'name': 'Samantha', 'locale': 'en-US'},
    {'name': 'Alex', 'locale': 'en-US'},
    {'name': 'Karen', 'locale': 'en-AU'},
  ];

  test('android: female token wins for female, male token for male', () {
    expect(pickVoice(android, 'female')!['name'], contains('female'));
    expect(pickVoice(android, 'male')!['name'], contains('male'));
  });

  test('ios: known gendered names resolve both ways', () {
    expect(pickVoice(ios, 'female')!['name'], 'Samantha');
    expect(pickVoice(ios, 'male')!['name'], 'Alex');
  });

  test('never returns a voice marked with the other gender token', () {
    final only = [
      {'name': 'en-us-x-sfb#female_1-local', 'locale': 'en-US'},
      {'name': 'en-us-x-tpf-network', 'locale': 'en-US'},
    ];
    expect(pickVoice(only, 'male')!['name'], 'en-us-x-tpf-network');
  });

  test('non-English voices are ignored; empty list returns null', () {
    expect(pickVoice([{'name': 'es-es-x-eee#female_1-local', 'locale': 'es-ES'}], 'female'), isNull);
    expect(pickVoice([], 'female'), isNull);
  });
}
