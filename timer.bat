@echo off & chcp 65001 >nul & python -x "%~f0" & pause & exit /b
# ============================================================
#  timer.bat - консольный таймер обратного отсчёта
#  Палитра: градиент от светло-розового к светло-голубому.
#  Запуск: двойной клик по файлу, ввести минуты, нажать Enter.
#  Требуется: Python в PATH, Windows 10+ (цвета ANSI/truecolor).
#  Как устроен файл: первая строка - команда для cmd, она запускает
#  Python на этом же файле (ключ -x пропускает первую строку),
#  всё остальное - обычный Python-код.
# ============================================================
import os
import sys
import time
from datetime import datetime, timedelta

DEFAULT_MINUTES = 5
BAR_WIDTH = 40

# --- палитра: меняй эти два цвета (R, G, B), чтобы сменить градиент ---
PINK = (255, 182, 213)   # светло-розовый
BLUE = (160, 215, 255)   # светло-голубой
EMPTY = (90, 90, 115)    # цвет незаполненной части бара
TEXT = (200, 190, 230)   # цвет подписей (лавандовый)

os.system("")  # включает обработку ANSI-цветов в консоли Windows

RESET, BOLD = "\033[0m", "\033[1m"

# Крупные цифры 3x5: каждый символ "█" рисуем двойной шириной
FONT = {
    "0": ["███", "█ █", "█ █", "█ █", "███"],
    "1": [" █ ", "██ ", " █ ", " █ ", "███"],
    "2": ["███", "  █", "███", "█  ", "███"],
    "3": ["███", "  █", "███", "  █", "███"],
    "4": ["█ █", "█ █", "███", "  █", "  █"],
    "5": ["███", "█  ", "███", "  █", "███"],
    "6": ["███", "█  ", "███", "█ █", "███"],
    "7": ["███", "  █", "  █", "  █", "  █"],
    "8": ["███", "█ █", "███", "█ █", "███"],
    "9": ["███", "█ █", "███", "  █", "███"],
    ":": [" ", "█", " ", "█", " "],
}


def rgb(c):
    """ANSI-код цвета текста (truecolor)."""
    return f"\033[38;2;{c[0]};{c[1]};{c[2]}m"


def mix(t):
    """Цвет на градиенте: t=0 - розовый, t=1 - голубой."""
    t = min(1.0, max(0.0, t))
    return tuple(round(a + (b - a) * t) for a, b in zip(PINK, BLUE))


def gradient(text, start=0.0, end=1.0):
    """Раскрашивает строку градиентом слева направо (пробелы не красим)."""
    n = max(1, len(text) - 1)
    out = []
    for i, ch in enumerate(text):
        out.append(ch if ch == " " else rgb(mix(start + (end - start) * i / n)) + ch)
    return "".join(out) + RESET


def big_text(text):
    """Склеивает крупные символы в 5 строк."""
    return ["  ".join(FONT[ch][r].replace("█", "██").replace(" ", "  ") for ch in text)
            for r in range(5)]


def ask_minutes():
    """Спрашиваем время, пока не введут число. Пустой ввод = значение по умолчанию."""
    while True:
        raw = input(f"Сколько минут? (Enter = {DEFAULT_MINUTES}): ").strip().replace(",", ".")
        if not raw:
            return float(DEFAULT_MINUTES)
        try:
            value = float(raw)
            if value > 0:
                return value
        except ValueError:
            pass
        print("  Введите положительное число, например 25 или 0.5\n")


def alarm():
    """Системный звук Windows (1 раз); на других ОС - обычный bell."""
    try:
        import winsound
        for _ in range(1):
            winsound.PlaySound(r"C:\Windows\Media\Alarm05.wav", winsound.SND_FILENAME)
            time.sleep(0.8)
    except ImportError:
        print("\a", end="")


def draw(left, total, finish_at, done=False):
    """Рисует экран: заголовок, большие цифры, прогресс-бар, время окончания."""
    h, rest = divmod(left, 3600)
    m, s = divmod(rest, 60)
    text = f"{h:02d}:{m:02d}:{s:02d}" if h else f"{m:02d}:{s:02d}"
    frac = left / total if total else 0
    pct = round((1 - frac) * 100)

    # Бар: заполненная часть - градиент розовый -> голубой, пустая - приглушённая
    filled = round(BAR_WIDTH * (1 - frac))
    bar = gradient("█" * filled, 0.0, filled / BAR_WIDTH if filled else 0.0)
    bar += rgb(EMPTY) + "░" * (BAR_WIDTH - filled) + RESET

    # Цифры: градиент по ширине, сдвигается к голубому по мере отсчёта
    shift = 1 - frac
    digits = [BOLD + gradient(row, shift * 0.5, 0.5 + shift * 0.5) for row in big_text(text)]

    title = BOLD + gradient("⏱  ТАЙМЕР", 0.0, 1.0)
    hint = rgb(TEXT) + f"Закончится в {finish_at:%H:%M:%S}   |   Ctrl+C - отмена" + RESET

    lines = ["", f"  {title}", ""]
    lines += [f"  {d}" for d in digits]
    lines += ["", f"  {bar} {rgb(mix(shift))}{pct:3d}%{RESET}", "", f"  {hint}"]
    if done:
        lines += ["", "  " + BOLD + gradient("★  ВРЕМЯ ВЫШЛО!  ★", 0.0, 1.0)]
    # \033[H - курсор в начало, \033[K - стереть хвост строки: экран не мигает
    sys.stdout.write("\033[H" + "".join(l + "\033[K\n" for l in lines) + "\033[J")
    sys.stdout.flush()


try:
    minutes = ask_minutes()
    total = int(minutes * 60)
    finish_at = datetime.now() + timedelta(seconds=total)
    end = time.monotonic() + total  # считаем по часам, а не по sleep
    sys.stdout.write("\033[2J\033[?25l")  # очистить экран, спрятать курсор
    while True:
        left = max(0, round(end - time.monotonic()))
        draw(left, total, finish_at)
        if left == 0:
            break
        time.sleep(0.2)
    draw(0, total, finish_at, done=True)
    alarm()
except (KeyboardInterrupt, EOFError):
    print(f"\n\n  {RESET}Отменено.")
finally:
    sys.stdout.write("\033[?25h" + RESET + "\n")  # вернуть курсор
