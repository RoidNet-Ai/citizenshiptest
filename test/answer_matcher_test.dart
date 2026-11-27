import 'package:citizenship_test/core/engine/answer_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnswerMatcher', () {
    test('exact official answer passes', () {
      final r = AnswerMatcher.grade('Thomas Jefferson', ['Thomas Jefferson']);
      expect(r.verdict, MatchVerdict.correct);
      expect(r.score, 1.0);
    });

    test('answer inside a longer sentence passes', () {
      final r = AnswerMatcher.grade(
        'I think the answer is Thomas Jefferson',
        ['Thomas Jefferson'],
      );
      expect(r.verdict, MatchVerdict.correct);
    });

    test('one accepted answer out of many is enough', () {
      final r = AnswerMatcher.grade('freedom of religion', [
        'freedom of religion',
        'freedom of speech',
        'freedom of the press',
      ]);
      expect(r.verdict, MatchVerdict.correct);
      expect(r.matchedAnswer, 'freedom of religion');
    });

    test('spoken number words match digits: one hundred vs 100', () {
      final r = AnswerMatcher.grade('There are one hundred senators', [
        '100',
        'one hundred (100)',
      ]);
      expect(r.verdict, MatchVerdict.correct);
    });

    test('digits match word answers: 4 vs four', () {
      final r = AnswerMatcher.grade('4 years', ['four (4) years']);
      expect(r.verdict, MatchVerdict.correct);
    });

    test('world war two matches World War II', () {
      final r = AnswerMatcher.grade('World War Two', [
        'World War I',
        'World War II',
      ]);
      expect(r.verdict, MatchVerdict.correct);
      expect(r.matchedAnswer, 'World War II');
    });

    test('year spoken as pairs matches digits: eighteen twelve vs 1812', () {
      final r = AnswerMatcher.grade('The war of eighteen twelve', [
        'War of 1812',
        'Mexican-American War',
        'Civil War',
      ]);
      expect(r.verdict, MatchVerdict.correct);
      expect(r.matchedAnswer, 'War of 1812');
    });

    test('partial answer is close, not correct', () {
      final r = AnswerMatcher.grade('freedom', [
        'freedom of religion',
        'freedom of speech',
      ]);
      expect(r.verdict, MatchVerdict.close);
    });

    test('unrelated answer is wrong', () {
      final r = AnswerMatcher.grade('apples and oranges', [
        'Thomas Jefferson',
      ]);
      expect(r.verdict, MatchVerdict.wrong);
    });

    test('empty transcript is wrong', () {
      final r = AnswerMatcher.grade('', ['Thomas Jefferson']);
      expect(r.verdict, MatchVerdict.wrong);
      expect(r.score, 0);
    });

    test('stopwords do not count toward the match', () {
      // "the of to in is" shares only stopwords with the answer.
      final r = AnswerMatcher.grade('the of to in is', [
        'the Constitution',
      ]);
      expect(r.verdict, MatchVerdict.wrong);
    });
  });
}
