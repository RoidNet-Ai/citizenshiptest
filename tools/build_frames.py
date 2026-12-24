#!/usr/bin/env python3
"""Build Play Store marketing frames (1080x1920) + feature graphic (1024x500)
from the 3x app screenshots in test/captures (1170x2532).

Design language: dark navy premium (matches the top competitor), eyebrow caps,
huge benefit-led headline (max ~5 words), one idea per frame, phone mockup
filling most of the width and slightly cropped at the bottom.
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1080, 1920
NAVY = (10, 20, 40)
NAVY_GLOW = (27, 58, 107)
GOLD = (240, 180, 76)
WHITE = (245, 248, 252)
SUB = (176, 190, 214)
BEZEL = (22, 30, 48)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Everything below lives in the repo: the Inter and Noto faces were vendored on
# 2026-12-24, and test/captures is where this repo's own screenshot test writes
# its 3x captures. Before that the compositor read /tmp/interx and
# /tmp/storeshots, so the frames could only be rebuilt on one machine.
INTER_DIR = os.path.join(ROOT, 'assets', 'fonts', 'inter')
INTER_VAR = os.path.join(INTER_DIR, 'InterVariable.ttf')
AR_DIR = os.path.join(ROOT, 'assets', 'fonts', 'noto_arabic')
SHOTS = os.path.join(ROOT, 'test', 'captures')
OUT_EN = 'store/frames/v2/en'
OUT_AR = 'store/frames/v2/ar'


def font_en(size, weight='ExtraBold'):
    name = {'Black': 'InterDisplay-Black.ttf',
            'ExtraBold': 'InterDisplay-ExtraBold.ttf',
            'Bold': 'InterDisplay-Bold.ttf'}.get(weight)
    if name:
        return ImageFont.truetype(os.path.join(INTER_DIR, name), size)
    return ImageFont.truetype(INTER_VAR, size)


def font_ar(size, weight='ExtraBold'):
    name = {'Black': 'NotoSansArabic-Black.ttf',
            'ExtraBold': 'NotoSansArabic-ExtraBold.ttf',
            'Bold': 'NotoSansArabic-Bold.ttf',
            'Regular': 'NotoSansArabic-Regular.ttf'}[weight]
    return ImageFont.truetype(os.path.join(AR_DIR, name), size)


RTL_KW = dict(direction='rtl', language='ar')


def rtl_len(draw, text, font):
    return draw.textlength(text, font=font, **RTL_KW)


def draw_rtl_mixed(draw, cx, y, logical_text, ar_font, latin_font, fill):
    """Draw an RTL-paragraph string that may contain Latin runs (Noto Sans
    Arabic has no Latin glyphs, so Latin runs use Inter). Logical segments
    are placed right-to-left, each drawn whole through raqm."""
    segs = []
    cur, cur_latin = '', None
    for ch in logical_text:
        latin = ch.isascii() and ch.isalpha()
        if cur_latin is None or latin == cur_latin:
            cur += ch
            cur_latin = latin
        else:
            segs.append((cur, cur_latin))
            cur, cur_latin = ch, latin
    if cur:
        segs.append((cur, cur_latin))
    pad = 10  # breathing room around Latin runs inside Arabic text
    widths = [rtl_len(draw, t, latin_font if lat else ar_font) +
              (pad if lat else 0) for t, lat in segs]
    x_right = cx + sum(widths) / 2
    for (t, lat), w in zip(segs, widths):
        kw = dict(direction='ltr') if lat else RTL_KW
        draw.text((x_right, y), t, font=latin_font if lat else ar_font,
                  fill=fill, anchor='ra', **kw)
        x_right -= w


def background():
    bg = Image.new('RGB', (W, H), NAVY)
    glow = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(glow)
    d.ellipse((-W // 2, -H // 3, W + W // 2, H // 2), fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(220))
    bg = Image.composite(Image.new('RGB', (W, H), NAVY_GLOW), bg, glow)
    return bg


def draw_tracked(draw, xy, text, font, fill, tracking=8, rtl=False):
    """Draw letter-spaced caps text centered at x."""
    x, y = xy
    widths = [draw.textlength(ch, font=font) for ch in text]
    total = sum(widths) + tracking * (len(text) - 1)
    cx = x - total / 2
    for ch, w in zip(text, widths):
        draw.text((cx, y), ch, font=font, fill=fill)
        cx += w + tracking


def phone_mockup(shot_path, screen_w=900):
    shot = Image.open(shot_path).convert('RGB')
    scale = screen_w / shot.width
    screen_h = int(shot.height * scale)
    shot = shot.resize((screen_w, screen_h), Image.LANCZOS)

    rad = int(screen_w * 0.115)
    bez = 16
    pw, ph = screen_w + 2 * bez, screen_h + 2 * bez
    mock = Image.new('RGBA', (pw + 120, ph + 120), (0, 0, 0, 0))

    # soft shadow
    sh = Image.new('RGBA', mock.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle(
        (60, 60 + 26, 60 + pw, 60 + ph + 26), radius=rad + bez, fill=(0, 0, 0, 170))
    mock.alpha_composite(sh.filter(ImageFilter.GaussianBlur(28)))
    # bezel
    ImageDraw.Draw(mock).rounded_rectangle(
        (60, 60, 60 + pw, 60 + ph), radius=rad + bez, fill=BEZEL)
    # screen
    mask = Image.new('L', (screen_w, screen_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, screen_w, screen_h),
                                           radius=rad, fill=255)
    mock.paste(shot, (60 + bez, 60 + bez), mask)
    return mock


def build_frame(shot, eyebrow, head_lines, sub, out_path, rtl=False):
    bg = background()
    d = ImageDraw.Draw(bg)
    cx = W // 2
    fnt_eye = font_ar(30, 'Bold') if rtl else font_en(30, 'Bold')
    fnt_head = font_ar(96, 'ExtraBold') if rtl else font_en(96, 'ExtraBold')
    fnt_sub = font_ar(40, 'Regular') if rtl else font_en(40, 'Regular')

    if rtl:
        # Arabic: single raqm-shaped call, centered. No letter tracking
        # (tracking breaks joining).
        d.text((cx, 118), eyebrow, font=fnt_eye, fill=GOLD,
               anchor='ma', **RTL_KW)
    else:
        draw_tracked(d, (cx, 118), eyebrow, fnt_eye, GOLD, tracking=10)

    y = 208
    for main, accent in head_lines:
        # auto-fit: shrink the headline font until the line fits with margin
        size = 96
        while True:
            fh = font_ar(size, 'ExtraBold') if rtl else font_en(size, 'ExtraBold')
            if rtl:
                mw = rtl_len(d, main, fh)
                aw = rtl_len(d, accent, fh) if accent else 0
                gap = rtl_len(d, '  ', fh)
            else:
                mw = d.textlength(main, font=fh)
                aw = d.textlength(accent, font=fh) if accent else 0
                gap = d.textlength(' ', font=fh)
            if mw + gap + aw <= W - 110 or size <= 60:
                break
            size -= 4
        if accent:
            if rtl:
                # RTL: main rightmost, accent to its left. Right-anchor both.
                x_right = cx + (mw + gap + aw) / 2
                d.text((x_right, y), main, font=fh, fill=WHITE,
                       anchor='ra', **RTL_KW)
                d.text((x_right - mw - gap, y), accent, font=fh, fill=GOLD,
                       anchor='ra', **RTL_KW)
            else:
                x = cx - (mw + gap + aw) / 2
                d.text((x, y), main, font=fh, fill=WHITE)
                d.text((x + mw + gap, y), accent, font=fh, fill=GOLD)
        else:
            if rtl:
                d.text((cx, y), main, font=fh, fill=WHITE,
                       anchor='ma', **RTL_KW)
            else:
                d.text((cx - mw / 2, y), main, font=fh, fill=WHITE)
        y += 118
    if rtl:
        draw_rtl_mixed(d, cx, y + 34, sub, fnt_sub, font_en(40), SUB)
    else:
        sw = d.textlength(sub, font=fnt_sub)
        d.text((cx - sw / 2, y + 16), sub, font=fnt_sub, fill=SUB)

    mock = phone_mockup(os.path.join(SHOTS, shot))
    mx = cx - mock.width // 2
    my = y + 130
    bg.paste(mock, (mx, my), mock)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.save(out_path, quality=92)
    print('wrote', out_path)


FRAMES_EN = [
    ('home.png', 'US CITIZENSHIP TEST 2027',
     [('Pass the', 'civics test')], 'All 128 official USCIS questions'),
    ('study.png', 'STUDY CARDS',
     [('Master every', 'answer')], 'Official answers, one card at a time'),
    ('practice.png', 'SMART PRACTICE',
     [('Fix your', 'weak spots')], 'Drills built from your mistakes'),
    ('exam.png', 'EXAM SIMULATOR',
     [('Walk in', 'ready')], 'Real 20-question interview format'),
    ('stats.png', 'READINESS TRACKER',
     [('Know when', "you're ready")], 'Streaks, mastery and exam history'),
]

FRAMES_AR = [
    ('ar/home.png', 'اختبار الجنسية الأمريكية 2027',
     [('اجتز', 'اختبار الجنسية')], 'كل أسئلة USCIS الرسمية الـ128'),
    ('ar/study.png', 'بطاقات الدراسة',
     [('أتقن كل', 'إجابة')], 'الإجابات الرسمية، بطاقة بعد بطاقة'),
    ('ar/practice.png', 'تدريب ذكي',
     [('عالج', 'نقاط ضعفك')], 'تمارين مبنية على أخطائك'),
    ('ar/exam.png', 'محاكاة الاختبار',
     [('ادخل المقابلة', 'بثقة')], 'صيغة المقابلة الحقيقية: 20 سؤالاً'),
    ('ar/stats.png', 'تتبّع الجاهزية',
     [('اعرف متى', 'تكون جاهزاً')], 'سلسلة الأيام والإتقان وسجل الاختبارات'),
]


def feature_graphic():
    fw, fh = 1024, 500
    bg = background().resize((fw, fh))
    d = ImageDraw.Draw(bg)
    f_title = font_en(64, 'Black')
    f_sub = font_en(30, 'Regular')
    d.text((56, 150), 'Citizenship Test', font=f_title, fill=WHITE)
    d.text((56, 228), 'Prep 2027', font=f_title, fill=GOLD)
    d.text((56, 330), 'All 128 official USCIS questions,\nsmart practice and exam simulation',
           font=f_sub, fill=SUB)
    mock = phone_mockup(os.path.join(SHOTS, 'home.png'), screen_w=330)
    mock = mock.rotate(-8, expand=True, resample=Image.BICUBIC)
    bg.paste(mock, (fw - mock.width + 40, 60), mock)
    os.makedirs('store/frames/v2', exist_ok=True)
    bg.save('store/frames/v2/feature_graphic.png', quality=92)
    print('wrote store/frames/v2/feature_graphic.png')


def feature_graphic_ar():
    """Arabic feature graphic: mirrored layout, text right / phone left,
    all Arabic through raqm."""
    fw, fh = 1024, 500
    bg = background().resize((fw, fh))
    d = ImageDraw.Draw(bg)
    f_title = font_ar(64, 'Black')
    f_sub = font_ar(30, 'Regular')
    xr = fw - 56
    d.text((xr, 150), 'اختبار الجنسية', font=f_title, fill=WHITE,
           anchor='ra', **RTL_KW)
    d.text((xr, 228), 'الأمريكية 2027', font=f_title, fill=GOLD,
           anchor='ra', **RTL_KW)
    d.text((xr, 330), 'كل الأسئلة الرسمية الـ128،', font=f_sub, fill=SUB,
           anchor='ra', **RTL_KW)
    d.text((xr, 372), 'تدريب ذكي ومحاكاة للامتحان', font=f_sub, fill=SUB,
           anchor='ra', **RTL_KW)
    mock = phone_mockup(os.path.join(SHOTS, 'home.png'), screen_w=330)
    mock = mock.rotate(8, expand=True, resample=Image.BICUBIC)
    bg.paste(mock, (40 - mock.width // 4, 60), mock)
    bg.save('store/frames/v2/feature_graphic_ar.png', quality=92)
    print('wrote store/frames/v2/feature_graphic_ar.png')


if __name__ == '__main__':
    for i, (shot, eye, head, sub) in enumerate(FRAMES_EN, 1):
        build_frame(shot, eye, head, sub, f'{OUT_EN}/frame_{i}.png')
    for i, (shot, eye, head, sub) in enumerate(FRAMES_AR, 1):
        build_frame(shot, eye, head, sub, f'{OUT_AR}/frame_{i}.png', rtl=True)
    feature_graphic()
    feature_graphic_ar()
