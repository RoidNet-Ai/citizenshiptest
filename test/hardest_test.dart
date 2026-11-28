// Hardest-questions stats section: ranking must be stable and correct.
import 'package:citizenship_test/core/models/models.dart';
import 'package:citizenship_test/features/stats/stats_page.dart';
import 'package:flutter_test/flutter_test.dart';

Question q(int n) => Question(
    n: n, text: 'q$n', answers: ['a$n'], star: false,
    section: 's', subsection: '', variable: false);

void main() {
  final pool = [for (var i = 1; i <= 8; i++) q(i)];

  test('ranks by wrong desc, breaks ties by fewer correct then number', () {
    final wrong = {'2025:1': 3, '2025:2': 3, '2025:3': 5, '2025:4': 1};
    final correct = {'2025:1': 0, '2025:2': 2};
    final top = pickHardest(pool, wrong, correct, '2025');
    expect(top.map((x) => x.n).toList(), [3, 1, 2, 4]);
  });

  test('respects the limit and skips never-wrong questions', () {
    final wrong = {for (var i = 1; i <= 7; i++) '2025:$i': 10 - i};
    final top = pickHardest(pool, wrong, const {}, '2025', limit: 3);
    expect(top.map((x) => x.n).toList(), [1, 2, 3]);
  });

  test('other test version counts do not leak in; empty when no wrongs', () {
    final wrong = {'2008:1': 9};
    expect(pickHardest(pool, wrong, const {}, '2025'), isEmpty);
    expect(pickHardest(pool, wrong, const {}, '2008').single.n, 1);
  });
}
