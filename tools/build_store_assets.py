#!/usr/bin/env python3
"""Build store assets v3 from the 3x app screenshots in test/captures.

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

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Everything below lives in the repo: the Inter and Noto faces were vendored on
# 2026-12-24, and test/captures is where this repo's own screenshot test writes
# its 3x captures. Before that the compositor read /tmp/interx and
# /tmp/storeshots, so the frames could only be rebuilt on one machine.
INTER_DIR = os.path.join(ROOT, 'assets', 'fonts', 'inter')
INTER_VAR = os.path.join(INTER_DIR, 'InterVariable.ttf')
AR_DIR = os.path.join(ROOT, 'assets', 'fonts', 'noto_arabic')
SHOTS = os.path.join(ROOT, 'test', 'captures')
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


HI_DIR = os.path.join(ROOT, 'assets', 'fonts', 'noto_hi')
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
     [('It grades', 'your voice')], 'Speech recognition checks your answers'),
    ('listen.png', 'LISTEN MODE',
     [('Hear every', 'question')], 'Hands-free audio review, anywhere'),
    ('reading.png', 'READING AND WRITING TESTS',
     [('Master the', 'English tests')], 'Official USCIS vocabulary lists'),
    ('n400.png', 'N-400 INTERVIEW PREP',
     [('Nail the', 'N-400 interview')], '102 real questions with officer insights'),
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
     [('يقيّم', 'صوتك')], 'التعرف على الكلام يتحقق من إجاباتك'),
    ('listen.png', 'وضع الاستماع',
     [('استمع إلى', 'كل سؤال')], 'مراجعة صوتية في أي مكان'),
    ('reading.png', 'اختبارا القراءة والكتابة',
     [('أتقن', 'اختبارات الإنجليزية')], 'قوائم المفردات الرسمية من USCIS'),
    ('n400.png', 'تحضير مقابلة N-400',
     [('أتقن', 'مقابلة N-400')], '102 سؤالاً حقيقياً مع رؤى الضابط'),
    # Apple only (slots 9-10)
    ('stats.png', 'تتبّع الجاهزية',
     [('اعرف متى', 'تكون جاهزاً')], 'سلسلة الأيام وخطة يومية، كلها على هاتفك'),
    ('officials.png', 'إجابات تتغيّر',
     [('إجابات تبقى', 'محدّثة')], 'من صفحات تحديثات USCIS الرسمية'),
]



# ------------------------------------------------- per-language copy (v3 l10n)
# ES / VI / TL use the latin path (Inter). HI / ZH use script paths.
FRAMES_ES = [
    ('home.png', 'EXAMEN DE CIUDADANÍA 2027',
     [('Aprueba el', 'examen de civismo')], 'Las 128 preguntas oficiales de USCIS'),
    ('study.png', 'PREGUNTAS OFICIALES USCIS',
     [('Todas las', 'preguntas oficiales')], 'Los bancos completos 2025 y 2008'),
    ('practice.png', 'PRÁCTICA DE CIUDADANÍA',
     [('Corrige tus', 'puntos débiles')], 'Ejercicios inteligentes con explicaciones'),
    ('exam.png', 'SIMULADOR DE EXAMEN',
     [('Entrena con', 'reglas reales')], '20 preguntas, 12 para aprobar'),
    ('interview.png', 'ENTREVISTA ORAL',
     [('Califica', 'tu voz')], 'Reconocimiento de voz revisa tus respuestas'),
    ('listen.png', 'MODO ESCUCHAR',
     [('Escucha cada', 'pregunta')], 'Repaso de audio en cualquier lugar'),
    ('reading.png', 'LECTURA Y ESCRITURA',
     [('Domina las', 'pruebas de inglés')], 'Vocabulario oficial de USCIS'),
    ('n400.png', 'ENTREVISTA N-400',
     [('Supera la', 'entrevista N-400')], '102 preguntas reales con análisis'),
    ('stats.png', 'SEGUIMIENTO',
     [('Descubre cuándo', 'estás listo')], 'Rachas y plan diario en tu teléfono'),
    ('officials.png', 'RESPUESTAS QUE CAMBIAN',
     [('Respuestas', 'actualizadas')], 'De las páginas de actualización de USCIS'),
]

FRAMES_ZH = [
    ('home.png', '美国入籍考试 2027',
     [('通过入籍', '公民考试')], 'USCIS 官方全部 128 题'),
    ('study.png', 'USCIS 官方考题',
     [('收录全部', '官方考题')], '2025 与 2008 完整题库'),
    ('practice.png', '入籍考试练习',
     [('攻克你的', '薄弱环节')], '智能练习附详细解析'),
    ('exam.png', '模拟考试',
     [('按真实规则', '训练')], '20 道题,答对 12 道通过'),
    ('interview.png', '口语面试',
     [('语音识别', '自动评分')], '说出答案，自动对照官方答案'),
    ('listen.png', '听题模式',
     [('收听每道', '考题')], '随时随地免提复习'),
    ('reading.png', '读写测试',
     [('掌握英语', '读写测试')], 'USCIS 官方词汇表'),
    ('n400.png', 'N-400 面试',
     [('从容应对', 'N-400 面试')], '102 道真实问题与考官解析'),
    ('stats.png', '备考追踪',
     [('知道何时', '准备就绪')], '连续打卡与每日计划'),
    ('officials.png', '答案会变化',
     [('答案保持', '最新')], '源自 USCIS 官方更新页面'),
]

FRAMES_VI = [
    ('home.png', 'THI QUỐC TỊCH MỸ 2027',
     [('Đậu bài', 'thi công dân')], 'Đủ 128 câu hỏi USCIS chính thức'),
    ('study.png', 'CÂU HỎI USCIS CHÍNH THỨC',
     [('Mọi câu hỏi', 'chính thức')], 'Trọn bộ ngân hàng 2025 và 2008'),
    ('practice.png', 'LUYỆN THI QUỐC TỊCH',
     [('Khắc phục', 'điểm yếu')], 'Bài tập thông minh, giải thích rõ'),
    ('exam.png', 'THI THỬ',
     [('Luyện theo', 'luật thật')], '20 câu hỏi, đúng 12 là đậu'),
    ('interview.png', 'PHỎNG VẤN NÓI',
     [('Chấm điểm', 'giọng nói bạn')], 'Nhận dạng giọng nói kiểm tra câu trả lời'),
    ('listen.png', 'CHẾ ĐỘ NGHE',
     [('Nghe từng', 'câu hỏi')], 'Ôn tập bằng âm thanh mọi nơi'),
    ('reading.png', 'ĐỌC VÀ VIẾT',
     [('Làm chủ', 'bài tiếng Anh')], 'Từ vựng chính thức của USCIS'),
    ('n400.png', 'PHỎNG VẤN N-400',
     [('Vượt qua', 'phỏng vấn N-400')], '102 câu hỏi thật kèm phân tích'),
    ('stats.png', 'THEO DÕI TIẾN ĐỘ',
     [('Biết khi nào', 'bạn sẵn sàng')], 'Chuỗi ngày học và kế hoạch mỗi ngày'),
    ('officials.png', 'ĐÁP ÁN THAY ĐỔI',
     [('Đáp án luôn', 'cập nhật')], 'Từ trang cập nhật của USCIS'),
]

FRAMES_TL = [
    ('home.png', 'US CITIZENSHIP TEST 2027',
     [('Ipasa ang', 'civics test')], 'Lahat ng 128 opisyal na tanong ng USCIS'),
    ('study.png', 'OPISYAL NA USCIS QUESTIONS',
     [('Bawat opisyal', 'na tanong')], 'Kumpletong 2025 at 2008 question banks'),
    ('practice.png', 'CITIZENSHIP TEST PRACTICE',
     [('Ayusin ang', 'weak spots')], 'Smart drills na may malinaw na paliwanag'),
    ('exam.png', 'MOCK EXAM SIMULATOR',
     [('Sanayin sa', 'real rules')], '20 tanong, 12 para pumasa'),
    ('interview.png', 'SPOKEN INTERVIEW PREP',
     [('I-grade ang', 'boses mo')], 'Speech recognition ang nagche-check ng sagot'),
    ('listen.png', 'LISTEN MODE',
     [('Pakinggan ang', 'bawat tanong')], 'Audio review kahit saan'),
    ('reading.png', 'READING AT WRITING TESTS',
     [('Masterin ang', 'English tests')], 'Opisyal na USCIS vocabulary lists'),
    ('n400.png', 'N-400 INTERVIEW PREP',
     [('I-master ang', 'N-400 interview')], '102 totoong tanong na may officer insights'),
    ('stats.png', 'READINESS TRACKER',
     [('Alamin kung', 'ready ka na')], 'Streaks at daily plan sa phone mo'),
    ('officials.png', 'MGA SAGOT NA NAGBABAGO',
     [('Sagot na laging', 'updated')], 'Mula sa USCIS update pages'),
]

FRAMES_HI = [
    ('home.png', 'US CITIZENSHIP TEST 2027',
     [('सिविक्स टेस्ट', 'पास करें')], 'USCIS के सभी 128 आधिकारिक प्रश्न'),
    ('study.png', 'USCIS आधिकारिक प्रश्न',
     [('हर आधिकारिक', 'प्रश्न')], '2025 और 2008 के पूरे प्रश्न बैंक'),
    ('practice.png', 'नागरिकता टेस्ट अभ्यास',
     [('अपनी कमजोरियां', 'दूर करें')], 'स्मार्ट ड्रिल, साफ़ व्याख्या'),
    ('exam.png', 'मॉक एग्ज़ाम सिम्युलेटर',
     [('असली नियमों पर', 'तैयारी')], '20 प्रश्न, पास के लिए 12'),
    ('interview.png', 'मौखिक इंटरव्यू',
     [('आपकी आवाज़', 'को ग्रेड करता है')], 'वॉयस रिकग्निशन आपके उत्तर जांचता है'),
    ('listen.png', 'सुनने का मोड',
     [('हर प्रश्न', 'सुनें')], 'कहीं भी ऑडियो रिवीज़न'),
    ('reading.png', 'रीडिंग व राइटिंग टेस्ट',
     [('अंग्रेज़ी टेस्ट', 'में महारत')], 'USCIS आधिकारिक शब्दावली सूची'),
    ('n400.png', 'N-400 इंटरव्यू',
     [('N-400 इंटरव्यू', 'निकालें')], '102 असली प्रश्न, अधिकारी की नज़र से'),
    ('stats.png', 'तैयारी ट्रैकर',
     [('जानें कब', 'आप तैयार')], 'स्ट्रीक और डेली प्लान आपके फ़ोन पर'),
    ('officials.png', 'बदलते उत्तर',
     [('उत्तर हमेशा', 'अपडेटेड')], 'USCIS अपडेट पेजों से'),
]

# lang -> (frames, script)
L10N_FRAMES = {
    'es': (FRAMES_ES, 'latin'),
    'zh': (FRAMES_ZH, 'zh'),
    'vi': (FRAMES_VI, 'latin'),
    'tl': (FRAMES_TL, 'latin'),
    'hi': (FRAMES_HI, 'hi'),
}

# Creative asset text per language: (title lines, tagline).
CREATIVE_L10N = {
    'es': (['Examen de', 'Ciudadanía 2027'],
           'Aprueba el examen de civismo con confianza', 'latin'),
    'zh': (['美国入籍考试', '2027'], '自信通过公民入籍考试', 'zh'),
    'vi': (['Thi Quốc Tịch Mỹ', '2027'], 'Tự tin đậu bài thi công dân Mỹ', 'latin'),
    'tl': (['Citizenship Test', 'Prep 2027'],
           'Ipasa ang USCIS civics test nang may kumpiyansa', 'latin'),
    'hi': (['अमेरिकी नागरिकता', 'परीक्षा 2027'],
           'आत्मविश्वास से सिविक्स टेस्ट पास करें', 'hi'),
}

# Feature graphic (1024x500) text per language: (2 title lines, 2 sub lines).
FEATURE_L10N = {
    'es': (['Examen de', 'Ciudadanía 2027'],
           ['Las 128 preguntas oficiales de USCIS,',
            'práctica inteligente y simulacro de examen'], 'latin'),
    'zh': (['美国入籍', '考试 2027'],
           ['USCIS 官方全部 128 题,', '智能练习与模拟考试'], 'zh'),
    'vi': (['Thi Quốc Tịch', 'Mỹ 2027'],
           ['Đủ 128 câu hỏi USCIS chính thức,',
            'luyện thông minh và thi thử'], 'latin'),
    'tl': (['Citizenship Test', 'Prep 2027'],
           ['Lahat ng 128 opisyal na tanong ng USCIS,',
            'smart practice at mock exam'], 'latin'),
    'hi': (['नागरिकता परीक्षा', '2027'],
           ['USCIS के सभी 128 आधिकारिक प्रश्न,',
            'स्मार्ट अभ्यास और मॉक एग्ज़ाम'], 'hi'),
}


def creative_l10n(lang, out_path):
    lines, tag, script = CREATIVE_L10N[lang]
    W, H = CREATIVE_W, CREATIVE_H
    bg = background(W, H)
    d = ImageDraw.Draw(bg)
    shots = os.path.join(SHOTS, lang)
    mock = phone_mockup(os.path.join(shots, 'home.png'), screen_w=1080)
    mock = mock.rotate(-6, expand=True, resample=Image.BICUBIC)
    f_title = font_script(script, 210, 'Black')
    f_tag = font_script(script, 88, 'Regular')
    x = SAFE_X0 + 160
    y = 980
    for i, ln in enumerate(lines):
        fill = WHITE if i == 0 else GOLD
        if script == 'latin':
            d.text((x, y + i * 260), ln, font=f_title, fill=fill)
        else:
            wln = mixed_ltr_width(d, ln, f_title, font_en(210, 'Black'),
                                  script)
            draw_mixed_ltr(d, x + wln / 2, y + i * 260, ln, f_title,
                           font_en(210, 'Black'), fill, script)
    if script == 'latin':
        d.text((x, y + 2 * 260 + 120), tag, font=f_tag, fill=SUB)
    else:
        wtag = mixed_ltr_width(d, tag, f_tag, font_en(88), script)
        draw_mixed_ltr(d, x + wtag / 2, y + 2 * 260 + 120, tag, f_tag,
                       font_en(88), SUB, script)
    mx = SAFE_X1 - mock.width - 200
    my = (H - mock.height) // 2
    bg.paste(mock, (mx, my), mock)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.save(out_path)
    print('wrote', out_path)


def feature_l10n(lang, out_path):
    lines, subs, script = FEATURE_L10N[lang]
    fw, fh = 1024, 500
    bg = background(fw * 4, fh * 4).resize((fw, fh))
    d = ImageDraw.Draw(bg)
    f_title = font_script(script, 64, 'Black')
    f_sub = font_script(script, 30, 'Regular')
    shots = os.path.join(SHOTS, lang)
    for i, ln in enumerate(lines):
        fill = WHITE if i == 0 else GOLD
        if script == 'latin':
            d.text((56, 150 + i * 78), ln, font=f_title, fill=fill)
        else:
            draw_mixed_ltr(d, 56 + mixed_ltr_width(d, ln, f_title,
                           font_en(64, 'Black'), script) / 2, 150 + i * 78,
                           ln, f_title, font_en(64, 'Black'), fill, script)
    for i, ln in enumerate(subs):
        if script == 'latin':
            d.text((56, 330 + i * 42), ln, font=f_sub, fill=SUB)
        else:
            draw_mixed_ltr(d, 56 + mixed_ltr_width(d, ln, f_sub,
                           font_en(30), script) / 2, 330 + i * 42,
                           ln, f_sub, font_en(30), SUB, script)
    mock = phone_mockup(os.path.join(shots, 'home.png'), screen_w=330)
    mock = mock.rotate(-8, expand=True, resample=Image.BICUBIC)
    bg.paste(mock, (fw - mock.width + 40, 60), mock)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.save(out_path, quality=92)
    print('wrote', out_path)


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
    # Per-language frames + creatives + feature graphics (l10n pass)
    for lang, (frames_l, script) in L10N_FRAMES.items():
        shots_dir = os.path.join(SHOTS, lang)
        for i, (shot, eye, head, sub) in enumerate(frames_l, 1):
            build_frame(shot, eye, head, sub,
                        f'{OUT}/play/{lang}/frame_{i}.png',
                        script=script, shots_dir=shots_dir)
            build_frame(shot, eye, head, sub,
                        f'{OUT}/apple/{lang}/frame_{i}.png',
                        script=script, shots_dir=shots_dir,
                        canvas=(APPLE_W, APPLE_H))
        for i in (9, 10):
            pp = f'{OUT}/play/{lang}/frame_{i}.png'
            if os.path.exists(pp):
                os.remove(pp)
        creative_l10n(lang, f'{OUT}/creative_{lang}.png')
        feature_l10n(lang, f'{OUT}/feature_{lang}.png')
