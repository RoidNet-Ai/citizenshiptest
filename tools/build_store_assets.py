#!/usr/bin/env python3
"""Build store assets v3 from the high-res app screenshots in /tmp/storeshots.

Outputs:
  store/frames/v3/play/en|ar   8 Google Play phone screenshots (1080x1920)
  store/frames/v3/apple/en|ar  10 App Store screenshots (1290x2796, 6.9")
  store/frames/v3/creative_en.png / creative_ar.png
      Apple universal creative asset (5244x2950, 16:9 PNG, no alpha),
      covering both the product page header (21:9) and search results (3:2).

Design language carries over from the approved v2 frames: dark navy premium,
gold accent, eyebrow caps, <=5-word benefit headline, one idea per frame,
phone mockup filling most of the width and cropped at the bottom.
Arabic is drawn as whole logical strings through raqm (direction='rtl',
language='ar'); Latin runs (USCIS, N-400, digits) use Inter via
draw_rtl_mixed. No ad-free / tracking claims, no Play-banned words.
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

NAVY = (10, 20, 40)
NAVY_GLOW = (27, 58, 107)
GOLD = (240, 180, 76)
WHITE = (245, 248, 252)
SUB = (176, 190, 214)
BEZEL = (22, 30, 48)

INTER_DIR = '/tmp/interx/extras/ttf'
INTER_VAR = '/tmp/interx/InterVariable.ttf'
AR_DIR = '/usr/share/fonts/truetype/noto'
SHOTS = '/tmp/storeshots'
OUT = 'store/frames/v3'

PLAY_W, PLAY_H = 1080, 1920
APPLE_W, APPLE_H = 1290, 2796          # 6.9" Dynamic Island, covers all smaller
CREATIVE_W, CREATIVE_H = 5244, 2950    # Apple universal creative asset (16:9)

# Safe zone for the universal asset: intersection of the 21:9 header crop
# (5244x2248 centered) and the 3:2 search crop (4425x2950 centered).
SAFE_X0, SAFE_X1 = 409, 4834
SAFE_Y0, SAFE_Y1 = 351, 2599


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


def rtl_segments(logical_text):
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
    return segs


def mixed_width(draw, text, ar_font, latin_font, pad=10):
    return sum(rtl_len(draw, t, latin_font if lat else ar_font) +
               (pad if lat else 0) for t, lat in rtl_segments(text))


def draw_rtl_mixed(draw, cx, y, logical_text, ar_font, latin_font, fill,
                   center=True):
    """Draw an RTL-paragraph string that may contain Latin runs (Noto Sans
    Arabic has no Latin glyphs, so Latin runs use Inter). Logical segments
    are placed right-to-left, each drawn whole through raqm. With
    center=False, cx is the right edge instead of the center."""
    pad = 10
    segs = rtl_segments(logical_text)
    widths = [rtl_len(draw, t, latin_font if lat else ar_font) +
              (pad if lat else 0) for t, lat in segs]
    x_right = cx + sum(widths) / 2 if center else cx
    for (t, lat), w in zip(segs, widths):
        kw = dict(direction='ltr') if lat else RTL_KW
        draw.text((x_right, y), t, font=latin_font if lat else ar_font,
                  fill=fill, anchor='ra', **kw)
        x_right -= w


HI_DIR = '/usr/share/fonts/truetype/noto'
ZH_DIR = 'test/fonts'


def font_script(script, size, weight):
    if script == 'hi':
        name = {'Black': 'NotoSansDevanagari-Black.ttf',
                'ExtraBold': 'NotoSansDevanagari-ExtraBold.ttf',
                'Bold': 'NotoSansDevanagari-Bold.ttf',
                'Regular': 'NotoSansDevanagari-Regular.ttf'}[weight]
        return ImageFont.truetype(os.path.join(HI_DIR, name), size)
    if script == 'zh':
        name = 'NotoSansSC-Bold.ttf' if weight != 'Regular' \
            else 'NotoSansSC-Regular.ttf'
        return ImageFont.truetype(os.path.join(ZH_DIR, name), size)
    return font_en(size, weight)


def mixed_ltr_width(draw, text, script_font, latin_font, script):
    total = 0
    for seg, lat in rtl_segments(text):
        if lat:
            total += draw.textlength(seg, font=latin_font)
        else:
            total += draw.textlength(seg, font=script_font,
                                     direction='ltr', language=script)
    return total


def draw_mixed_ltr(draw, cx, y, text, script_font, latin_font, fill, script):
    """Draw an LTR string that mixes Latin runs (Inter) with Devanagari or
    CJK runs (raqm-shaped script font). cx is the horizontal center."""
    x = cx - mixed_ltr_width(draw, text, script_font, latin_font, script) / 2
    for seg, lat in rtl_segments(text):
        if lat:
            draw.text((x, y), seg, font=latin_font, fill=fill)
            x += draw.textlength(seg, font=latin_font)
        else:
            draw.text((x, y), seg, font=script_font, fill=fill,
                      direction='ltr', language=script)
            x += draw.textlength(seg, font=script_font,
                                 direction='ltr', language=script)


def background(w, h):
    bg = Image.new('RGB', (w, h), NAVY)
    glow = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(glow)
    d.ellipse((-w // 2, -h // 3, w + w // 2, h // 2), fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(int(w * 0.204)))
    bg = Image.composite(Image.new('RGB', (w, h), NAVY_GLOW), bg, glow)
    return bg


def draw_tracked(draw, xy, text, font, fill, tracking=8):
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
    bez = max(10, int(screen_w * 0.018))
    pw, ph = screen_w + 2 * bez, screen_h + 2 * bez
    pad = int(screen_w * 0.13)
    mock = Image.new('RGBA', (pw + 2 * pad, ph + 2 * pad), (0, 0, 0, 0))

    sh = Image.new('RGBA', mock.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle(
        (pad, pad + 26, pad + pw, pad + ph + 26),
        radius=rad + bez, fill=(0, 0, 0, 170))
    mock.alpha_composite(sh.filter(ImageFilter.GaussianBlur(int(pad * 0.47))))
    ImageDraw.Draw(mock).rounded_rectangle(
        (pad, pad, pad + pw, pad + ph), radius=rad + bez, fill=BEZEL)
    mask = Image.new('L', (screen_w, screen_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, screen_w, screen_h),
                                           radius=rad, fill=255)
    mock.paste(shot, (pad + bez, pad + bez), mask)
    return mock


def build_frame(shot, eyebrow, head_lines, sub, out_path, rtl=False,
                canvas=(PLAY_W, PLAY_H), script='latin', shots_dir=SHOTS):
    # script: 'latin' (Inter), 'hi' (Noto Sans Devanagari + Inter for Latin
    # runs), 'zh' (Noto Sans SC, covers Latin). Arabic uses rtl=True.
    W, H = canvas
    sx, sy = W / 1080.0, H / 1920.0
    bg = background(W, H)
    d = ImageDraw.Draw(bg)
    cx = W // 2
    fnt_eye = (font_ar(int(30 * sx), 'Bold') if rtl
               else font_script(script, int(30 * sx), 'Bold'))

    if rtl:
        draw_rtl_mixed(d, cx, int(118 * sy), eyebrow, fnt_eye,
                       font_en(int(30 * sx), 'Bold'), GOLD)
    elif script == 'latin':
        draw_tracked(d, (cx, int(118 * sy)), eyebrow, fnt_eye, GOLD,
                     tracking=int(10 * sx))
    else:
        draw_mixed_ltr(d, cx, int(118 * sy), eyebrow, fnt_eye,
                       font_en(int(30 * sx), 'Bold'), GOLD, script)

    y = int(208 * sy)
    for main, accent in head_lines:
        size = int(96 * sx)
        while True:
            fh = (font_ar(size, 'ExtraBold') if rtl
                  else font_script(script, size, 'ExtraBold'))
            fl = font_en(size, 'ExtraBold')
            if rtl:
                mw = mixed_width(d, main, fh, fl)
                aw = mixed_width(d, accent, fh, fl) if accent else 0
                gap = rtl_len(d, '  ', fh)
            elif script != 'latin':
                mw = mixed_ltr_width(d, main, fh, fl, script)
                aw = mixed_ltr_width(d, accent, fh, fl, script) if accent else 0
                gap = d.textlength(' ', font=fl)
            else:
                mw = d.textlength(main, font=fh)
                aw = d.textlength(accent, font=fh) if accent else 0
                gap = d.textlength(' ', font=fh)
            if mw + gap + aw <= W - int(110 * sx) or size <= int(60 * sx):
                break
            size -= 4
        if accent:
            if rtl:
                x_right = cx + (mw + gap + aw) / 2
                draw_rtl_mixed(d, x_right, y, main, fh, fl, WHITE,
                               center=False)
                draw_rtl_mixed(d, x_right - mw - gap, y, accent, fh, fl,
                               GOLD, center=False)
            elif script != 'latin':
                x = cx - (mw + gap + aw) / 2
                draw_mixed_ltr(d, x + mw / 2, y, main, fh, fl, WHITE, script)
                draw_mixed_ltr(d, x + mw + gap + aw / 2, y, accent, fh, fl,
                               GOLD, script)
            else:
                x = cx - (mw + gap + aw) / 2
                d.text((x, y), main, font=fh, fill=WHITE)
                d.text((x + mw + gap, y), accent, font=fh, fill=GOLD)
        else:
            if rtl:
                draw_rtl_mixed(d, cx, y, main, fh, fl, WHITE)
            elif script != 'latin':
                draw_mixed_ltr(d, cx, y, main, fh, fl, WHITE, script)
            else:
                d.text((cx - mw / 2, y), main, font=fh, fill=WHITE)
        y += int(118 * sy)
    fnt_sub = (font_ar(int(40 * sx), 'Regular') if rtl
               else font_script(script, int(40 * sx), 'Regular'))
    if rtl:
        draw_rtl_mixed(d, cx, y + int(34 * sy), sub, fnt_sub,
                       font_en(int(40 * sx)), SUB)
    elif script != 'latin':
        draw_mixed_ltr(d, cx, y + int(34 * sy), sub, fnt_sub,
                       font_en(int(40 * sx)), SUB, script)
    else:
        sw = d.textlength(sub, font=fnt_sub)
        d.text((cx - sw / 2, y + int(16 * sy)), sub, font=fnt_sub, fill=SUB)

    mock = phone_mockup(os.path.join(shots_dir, shot),
                        screen_w=int(900 * sx))
    mx = cx - mock.width // 2
    my = y + int(130 * sy)
    bg.paste(mock, (mx, my), mock)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.save(out_path, quality=92)
    print('wrote', out_path)


# ---------------------------------------------------------------- copy
# 8 shared frames (Play). Apple adds frames 9-10.
FRAMES_EN = [
    ('home.png', 'US CITIZENSHIP TEST 2027',
     [('Pass the', 'civics test')], 'All 128 official USCIS questions'),
    ('study.png', 'OFFICIAL USCIS QUESTIONS',
     [('Every official', 'question')], 'The full 2025 and 2008 question banks'),
    ('practice.png', 'CITIZENSHIP TEST PRACTICE',
     [('Fix your', 'weak spots')], 'Smart drills with clear explanations'),
    ('exam.png', 'MOCK EXAM SIMULATOR',
     [('Train on the', 'real rules')], '20 questions, 12 to pass, like the interview'),
    ('interview.png', 'SPOKEN INTERVIEW PREP',
     [('Rehearse the', 'oral interview')], 'Answer out loud with official answers'),
    ('listen.png', 'LISTEN MODE',
     [('Hear every', 'question')], 'Hands-free audio review, anywhere'),
    ('reading.png', 'READING AND WRITING TESTS',
     [('Master the', 'English tests')], 'Official USCIS vocabulary lists'),
    ('n400.png', 'N-400 INTERVIEW PREP',
     [('Nail the', 'N-400 interview')], '47 real questions with officer insights'),
    # Apple only (slots 9-10)
    ('stats.png', 'READINESS TRACKER',
     [('Know when', "you're ready")], 'Streaks and a daily plan, all on your phone'),
    ('officials.png', 'ANSWERS THAT CHANGE',
     [('Answers that', 'stay current')], 'Sourced from USCIS update pages'),
]

FRAMES_AR = [
    ('home.png', 'اختبار الجنسية الأمريكية 2027',
     [('اجتز', 'اختبار الجنسية')], 'كل أسئلة USCIS الرسمية الـ128'),
    ('study.png', 'أسئلة USCIS الرسمية',
     [('كل سؤال', 'رسمي')], 'بنكا أسئلة 2025 و2008 كاملين'),
    ('practice.png', 'تدريب اختبار الجنسية',
     [('عالج', 'نقاط ضعفك')], 'تمارين ذكية مع شروحات واضحة'),
    ('exam.png', 'محاكاة الاختبار',
     [('تدرّب على', 'القواعد الحقيقية')], '20 سؤالاً، 12 للنجاح'),
    ('interview.png', 'تحضير المقابلة الشفهية',
     [('تمرّن على', 'المقابلة الشفهية')], 'أجب بصوت عالٍ مع الإجابات الرسمية'),
    ('listen.png', 'وضع الاستماع',
     [('استمع إلى', 'كل سؤال')], 'مراجعة صوتية في أي مكان'),
    ('reading.png', 'اختبارا القراءة والكتابة',
     [('أتقن', 'اختبارات الإنجليزية')], 'قوائم المفردات الرسمية من USCIS'),
    ('n400.png', 'تحضير مقابلة N-400',
     [('أتقن', 'مقابلة N-400')], '47 سؤالاً حقيقياً مع رؤى الضابط'),
    # Apple only (slots 9-10)
    ('stats.png', 'تتبّع الجاهزية',
     [('اعرف متى', 'تكون جاهزاً')], 'سلسلة الأيام وخطة يومية، كلها على هاتفك'),
    ('officials.png', 'إجابات تتغيّر',
     [('إجابات تبقى', 'محدّثة')], 'من صفحات تحديثات USCIS الرسمية'),
]


# ------------------------------------------------------- creative asset
def creative_asset(rtl, out_path):
    """Apple universal creative asset (16:9). Brand-led: app name, one
    tagline, one phone. Every key element stays inside the safe zone shared
    by the 21:9 header crop and the 3:2 search crop."""
    W, H = CREATIVE_W, CREATIVE_H
    bg = background(W, H)
    d = ImageDraw.Draw(bg)

    mock = phone_mockup(os.path.join(SHOTS, 'home.png'), screen_w=1080)
    mock = mock.rotate(6 if rtl else -6, expand=True, resample=Image.BICUBIC)

    f_title = font_ar(210, 'Black') if rtl else font_en(210, 'Black')
    f_tag = font_ar(88, 'Regular') if rtl else font_en(88, 'Regular')

    if rtl:
        lines = ['اختبار الجنسية', 'الأمريكية 2027']
        tag = 'استعد لاجتياز اختبار الجنسية بثقة'
        xr = SAFE_X1 - 120
        y = 980
        for i, ln in enumerate(lines):
            d.text((xr, y + i * 260), ln, font=f_title,
                   fill=WHITE if i == 0 else GOLD, anchor='ra', **RTL_KW)
        draw_rtl_mixed(d, xr, y + 2 * 260 + 120,
                       tag, f_tag, font_en(88), SUB, center=False)
        mx = SAFE_X0 + 260
    else:
        lines = ['Citizenship Test', 'Prep 2027']
        tag = 'Pass the USCIS civics test with confidence'
        x = SAFE_X0 + 160
        y = 980
        for i, ln in enumerate(lines):
            d.text((x, y + i * 260), ln, font=f_title,
                   fill=WHITE if i == 0 else GOLD)
        d.text((x, y + 2 * 260 + 120), tag, font=f_tag, fill=SUB)
        mx = SAFE_X1 - mock.width - 200

    my = (H - mock.height) // 2
    bg.paste(mock, (mx, my), mock)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.save(out_path)  # PNG, no alpha
    print('wrote', out_path)


if __name__ == '__main__':
    for i, (shot, eye, head, sub) in enumerate(FRAMES_EN, 1):
        build_frame(shot, eye, head, sub, f'{OUT}/play/en/frame_{i}.png')
        if i <= 10:
            build_frame(shot, eye, head, sub, f'{OUT}/apple/en/frame_{i}.png',
                        canvas=(APPLE_W, APPLE_H))
    for i, (shot, eye, head, sub) in enumerate(FRAMES_AR, 1):
        build_frame(shot, eye, head, sub, f'{OUT}/play/ar/frame_{i}.png',
                    rtl=True)
        build_frame(shot, eye, head, sub, f'{OUT}/apple/ar/frame_{i}.png',
                    rtl=True, canvas=(APPLE_W, APPLE_H))
    # Play uses only the first 8
    for lang in ('en', 'ar'):
        for i in (9, 10):
            p = f'{OUT}/play/{lang}/frame_{i}.png'
            if os.path.exists(p):
                os.remove(p)
    creative_asset(False, f'{OUT}/creative_en.png')
    creative_asset(True, f'{OUT}/creative_ar.png')
