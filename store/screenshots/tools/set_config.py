# -*- coding: utf-8 -*-
"""The citizenship set's copy, in one place, so a gate can read it.

Extracted from tools/build_store_assets.py, which keeps its captions inline
beside 640 lines of drawing code. That script also reads its fonts from
/usr/share/fonts and its captures from /tmp/storeshots, so the committed frames
cannot be rebuilt from this repo at all - this file makes the COPY readable and
gate-able, and the art still needs a rebuild with its inputs inside the repo
before it can be re-shot.

No price, no free claim, no ranking claim: the tier belongs in the listing text,
where a reader can check it.
"""

# (capture, eyebrow, headline lines, subline), in frame order.
FRAMES_EN = [('home.png',
  'US CITIZENSHIP TEST 2027',
  [('Pass the', 'civics test')],
  'All 128 official USCIS questions'),
 ('study.png',
  'OFFICIAL USCIS QUESTIONS',
  [('Every official', 'question')],
  'The full 2025 and 2008 question banks'),
 ('practice.png',
  'CITIZENSHIP TEST PRACTICE',
  [('Fix your', 'weak spots')],
  'Smart drills with clear explanations'),
 ('exam.png',
  'MOCK EXAM SIMULATOR',
  [('Train on the', 'real rules')],
  '20 questions, 12 to pass, like the interview'),
 ('interview.png',
  'SPOKEN INTERVIEW PREP',
  [('It grades', 'your voice')],
  'Speech recognition checks your answers'),
 ('listen.png',
  'LISTEN MODE',
  [('Hear every', 'question')],
  'Hands-free audio review, anywhere'),
 ('reading.png',
  'READING AND WRITING TESTS',
  [('Master the', 'English tests')],
  'Official USCIS vocabulary lists'),
 ('n400.png',
  'N-400 INTERVIEW PREP',
  [('Nail the', 'N-400 interview')],
  '102 real questions with officer insights'),
 ('stats.png',
  'READINESS TRACKER',
  [('Know when', "you're ready")],
  'Streaks and a daily plan, all on your phone'),
 ('officials.png',
  'ANSWERS THAT CHANGE',
  [('Answers that', 'stay current')],
  'Sourced from USCIS update pages')]

FRAMES_AR = [('home.png',
  'اختبار الجنسية الأمريكية 2027',
  [('اجتز', 'اختبار الجنسية')],
  'كل أسئلة USCIS الرسمية الـ128'),
 ('study.png',
  'أسئلة USCIS الرسمية',
  [('كل سؤال', 'رسمي')],
  'بنكا أسئلة 2025 و2008 كاملين'),
 ('practice.png',
  'تدريب اختبار الجنسية',
  [('عالج', 'نقاط ضعفك')],
  'تمارين ذكية مع شروحات واضحة'),
 ('exam.png',
  'محاكاة الاختبار',
  [('تدرّب على', 'القواعد الحقيقية')],
  '20 سؤالاً، 12 للنجاح'),
 ('interview.png',
  'تحضير المقابلة الشفهية',
  [('يقيّم', 'صوتك')],
  'التعرف على الكلام يتحقق من إجاباتك'),
 ('listen.png',
  'وضع الاستماع',
  [('استمع إلى', 'كل سؤال')],
  'مراجعة صوتية في أي مكان'),
 ('reading.png',
  'اختبارا القراءة والكتابة',
  [('أتقن', 'اختبارات الإنجليزية')],
  'قوائم المفردات الرسمية من USCIS'),
 ('n400.png',
  'تحضير مقابلة N-400',
  [('أتقن', 'مقابلة N-400')],
  '102 سؤالاً حقيقياً مع رؤى الضابط'),
 ('stats.png',
  'تتبّع الجاهزية',
  [('اعرف متى', 'تكون جاهزاً')],
  'سلسلة الأيام وخطة يومية، كلها على هاتفك'),
 ('officials.png',
  'إجابات تتغيّر',
  [('إجابات تبقى', 'محدّثة')],
  'من صفحات تحديثات USCIS الرسمية')]


def as_frames():
    """The copy in the shape sheet.gates.no_price_claims reads."""
    frames = []
    for lang, frameset in (("en", FRAMES_EN), ("ar", FRAMES_AR)):
        for _cap, eyebrow, lines, sub in frameset:
            # a headline here is a list of (left, right) fragments; the gate
            # reads one string per line, so the fragments are joined per line.
            text = " ".join(" ".join(part) if isinstance(part, tuple) else part
                            for part in lines)
            frames.append({"lang": lang, "pill": eyebrow, "sub": sub,
                           "lines": [[(text, True)]]})
    return frames


def as_brand():
    return {"brand": {}}
