import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/core/services/mock_quota.dart';
import 'package:citizenship_test/core/services/pro_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('free users see only the first 20 questions', () {
    ProService.proNotifier.value = false;
    final all = List<int>.generate(128, (i) => i);
    expect(ProService.limitFree(all).length, 20);
    expect(ProService.limitFree(all).first, 0);
    ProService.proNotifier.value = true;
    expect(ProService.limitFree(all).length, 128);
    ProService.proNotifier.value = false;
  });

  test('one free mock in total, not per day', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await MockQuota.canStartFree(), isTrue);
    await MockQuota.recordStart();
    expect(await MockQuota.canStartFree(), isFalse);
  });
}
