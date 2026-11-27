/// Grades a spoken answer transcript against the official accepted answers.
/// Pure Dart so the grading logic is fully unit-testable; no platform code.
library;

/// How well the transcript matched.
enum MatchVerdict { correct, close, wrong }

class MatchResult {
  const MatchResult({
    required this.verdict,
    required this.score,
    required this.matchedAnswer,
  });

  final MatchVerdict verdict;

  /// Best content-word recall across all accepted answers (0..1).
  final double score;

  /// The accepted answer that matched best ('' when none).
  final String matchedAnswer;
}

class AnswerMatcher {
  AnswerMatcher._();

  /// Function words that carry no answer meaning.
  static const _stopwords = {
    'a', 'an', 'the', 'of', 'to', 'in', 'is', 'are', 'was', 'were', 'for',
    'on', 'as', 'by', 'at', 'from', 'with', 'and', 'or', 'it', 'its',
    'this', 'that', 'these', 'those', 'be', 'been', 'being', 'do', 'does',
    'did', 'has', 'have', 'had', 'we', 'you', 'he', 'she', 'they',
    'his', 'her', 'their', 'our', 'your', 'my', 'what', 'who', 'whom',
    'when', 'where', 'why', 'how', 'which', 'name', 'say', 'said',
    'um', 'uh', 'er', 'ah', 'like', 'think', 'believe', 'guess', 'maybe',
    'answer', 'question', 'because', 'so', 'there', 'here', 'can', 'could',
    'would', 'should', 'will', 'shall', 'may', 'might', 'must', 'not',
  };

  static const _digitWords = {
    '0': 'zero', '1': 'one', '2': 'two', '3': 'three', '4': 'four',
    '5': 'five', '6': 'six', '7': 'seven', '8': 'eight', '9': 'nine',
    '10': 'ten', '11': 'eleven', '12': 'twelve', '13': 'thirteen',
    '14': 'fourteen', '15': 'fifteen', '16': 'sixteen', '17': 'seventeen',
    '18': 'eighteen', '19': 'nineteen', '20': 'twenty', '30': 'thirty',
    '40': 'forty', '50': 'fifty', '60': 'sixty', '70': 'seventy',
    '80': 'eighty', '90': 'ninety',
  };

  static const _wordDigits = {
    'zero': '0', 'one': '1', 'two': '2', 'three': '3', 'four': '4',
    'five': '5', 'six': '6', 'seven': '7', 'eight': '8', 'nine': '9',
    'ten': '10', 'eleven': '11', 'twelve': '12', 'thirteen': '13',
    'fourteen': '14', 'fifteen': '15', 'sixteen': '16', 'seventeen': '17',
    'eighteen': '18', 'nineteen': '19', 'twenty': '20', 'thirty': '30',
    'forty': '40', 'fifty': '50', 'sixty': '60', 'seventy': '70',
    'eighty': '80', 'ninety': '90', 'hundred': '100', 'thousand': '1000',
  };

  /// Roman numerals that show up in official answers (World War II etc.).
  static const _romans = {'i': '1', 'ii': '2', 'iii': '3', 'iv': '4'};

  /// Grades [transcript] against [acceptedAnswers]. Returns the best
  /// match. Content-word recall >= 0.75 counts as correct (the officer
  /// accepts any one of the listed answers, paraphrased); 0.45-0.75 is
  /// close enough that the user should compare and self-decide.
  static MatchResult grade(String transcript, List<String> acceptedAnswers) {
    final said = _allVariants(transcript);
    if (said.isEmpty || acceptedAnswers.isEmpty) {
      return const MatchResult(
          verdict: MatchVerdict.wrong, score: 0, matchedAnswer: '');
    }
    var best = 0.0;
    var bestAnswer = '';
    for (final answer in acceptedAnswers) {
      final needed = _contentWords(answer).toList();
      if (needed.isEmpty) continue;
      var hit = 0;
      for (final w in needed) {
        if (said.contains(w)) hit++;
      }
      final recall = hit / needed.length;
      if (recall > best) {
        best = recall;
        bestAnswer = answer;
      }
    }
    final verdict = best >= 0.75
        ? MatchVerdict.correct
        : (best >= 0.45 ? MatchVerdict.close : MatchVerdict.wrong);
    return MatchResult(verdict: verdict, score: best, matchedAnswer: bestAnswer);
  }

  /// Content words of [text] plus number-form variants: digits expand to
  /// words ("100" -> {one, hundred}, "1812" -> {eighteen, twelve}),
  /// number words map to digits ("one" -> "1"), and spoken year forms
  /// collapse to digits ("eighteen twelve" -> 1812).
  static Set<String> _allVariants(String text) {
    final tokens = _tokenize(text);
    final out = <String>{};
    for (final w in tokens) {
      out.add(w);
      final digit = _wordDigits[w];
      if (digit != null) out.add(digit);
      if (RegExp(r'^\d+$').hasMatch(w)) {
        out.addAll(_expandDigits(w));
      }
    }
    // Spoken years: "eighteen twelve" -> 1812, "seventeen seventy six"
    // -> 1776, "two thousand six" -> 2006.
    final nums = tokens
        .map((t) => _wordDigits[t] ?? (RegExp(r'^\d+$').hasMatch(t) ? t : null))
        .toList();
    for (var i = 0; i < nums.length; i++) {
      final v = nums[i];
      if (v == null) continue;
      final n = int.parse(v);
      if (n >= 10 && n < 20 && i + 1 < nums.length && nums[i + 1] != null) {
        var second = int.parse(nums[i + 1]!);
        if (second >= 20 &&
            second < 100 &&
            second % 10 == 0 &&
            i + 2 < nums.length &&
            nums[i + 2] != null) {
          final third = int.parse(nums[i + 2]!);
          if (third < 10) second += third;
        }
        if (second < 100) {
          out.add('$n${second.toString().padLeft(2, '0')}');
        }
      }
      if (n < 10 && i + 1 < tokens.length && tokens[i + 1] == 'thousand') {
        var year = n * 1000;
        if (i + 2 < nums.length && nums[i + 2] != null) {
          year += int.parse(nums[i + 2]!);
        }
        out.add('$year');
      }
    }
    return out;
  }

  /// Expands a digit token into plausible spoken word forms.
  static Set<String> _expandDigits(String digits) {
    final out = <String>{};
    final direct = _digitWords[digits];
    if (direct != null) {
      out.addAll(direct.split(' '));
      return out;
    }
    final n = int.tryParse(digits);
    if (n == null) return out;
    if (n > 20 && n < 100) {
      final tens = (n ~/ 10) * 10;
      final ones = n % 10;
      final t = _digitWords['$tens'];
      final o = _digitWords['$ones'];
      if (t != null) {
        out.add(t);
        if (o != null) out.add(o);
      }
    } else if (n >= 1100 && n <= 1999 && digits.length == 4) {
      // Years spoken as two pairs: 1812 -> "eighteen twelve".
      out.addAll(_expandDigits(digits.substring(0, 2)));
      out.addAll(_expandDigits(digits.substring(2)));
    } else if (n >= 2000 && n <= 2009) {
      out.add('two');
      out.add('thousand');
      final o = _digitWords['${n - 2000}'];
      if (o != null) out.add(o);
    } else if (n == 100) {
      out.addAll(['one', 'hundred']);
    }
    return out;
  }

  static Set<String> _contentWords(String text) => _tokenize(text).toSet();

  /// Lowercases, strips punctuation, maps roman numerals to digits
  /// ("World War II" -> {world, war, 2}) and drops stopwords, preserving
  /// token order so year-pair detection can see consecutive numbers.
  static List<String> _tokenize(String text) {
    final cleaned = text
        .toLowerCase()
        .replaceAll(RegExp(r"['\u2019]"), '')
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    return cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !_stopwords.contains(w))
        .map((w) => _romans[w] ?? w)
        .where((w) => w.length > 1 || RegExp(r'^\d$').hasMatch(w))
        .toList();
  }
}
