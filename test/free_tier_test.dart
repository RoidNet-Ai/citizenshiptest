import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/core/models/models.dart';
import 'package:citizenship_test/core/services/mock_quota.dart';
import 'package:citizenship_test/core/services/pro_service.dart';

Question _q(int n, String section) => Question(
  n: n,
  text: 'Q$n',
  answers: const ['A'],
  star: false,
  section: section,
  subsection: '',
  variable: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('free tier is 35% per section, capped at 100', () {
    expect(ProService.freeCountFor(72), 25);
    expect(ProService.freeCountFor(46), 16);
    expect(ProService.freeCountFor(10), 3);
    expect(ProService.freeCountFor(100), 35);
    expect(ProService.freeCountFor(1000), 100);
    expect(ProService.freeCountFor(2), 1);
    expect(ProService.freeCountFor(0), 0);
  });

  test('limitFree opens 35% of every section, Pro opens all', () {
    ProService.proNotifier.value = false;
    ProService.bonusNotifier.value = 0;
    final items = [
      for (var i = 0; i < 72; i++) _q(i, 'Government'),
      for (var i = 72; i < 118; i++) _q(i, 'History'),
      for (var i = 118; i < 128; i++) _q(i, 'Symbols'),
    ];
    final open = ProService.limitFree(items);
    expect(open.length, 25 + 16 + 3);
    expect(open.where((q) => q.section == 'Government').length, 25);
    expect(open.where((q) => q.section == 'History').length, 16);
    expect(open.where((q) => q.section == 'Symbols').length, 3);
    expect(ProService.lockedCount(items), 128 - 44);
    ProService.proNotifier.value = true;
    expect(ProService.limitFree(items).length, 128);
    ProService.proNotifier.value = false;
  });

  test('rewarded unlock opens 10 more questions and persists', () async {
    SharedPreferences.setMockInitialValues({});
    ProService.proNotifier.value = false;
    ProService.bonusNotifier.value = 0;
    final items = [for (var i = 0; i < 128; i++) _q(i, 'Government')];
    expect(ProService.limitFree(items).length, 44);
    await ProService.grantRewardedUnlock();
    expect(ProService.bonusUnlocked, 10);
    expect(ProService.limitFree(items).length, 54);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('rewardedBonusQuestions'), 10);
    ProService.bonusNotifier.value = 0;
  });

  test('one free mock in total, not per day', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await MockQuota.canStartFree(), isTrue);
    await MockQuota.recordStart();
    expect(await MockQuota.canStartFree(), isFalse);
  });
}
