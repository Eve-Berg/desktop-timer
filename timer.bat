@echo off & chcp 65001 >nul & python -x "%~f0" & pause & exit /b
# Консольный таймер. Двойной клик -> ввести минуты -> Enter.
# Первая строка запускает Python на этом же файле, дальше обычный Python-код.
import os, time

os.system("")  # включает цвета в консоли Windows

PINK, BLUE = (255, 182, 213), (160, 215, 255)  # градиент: светло-розовый -> светло-голубой
BAR = 40                                       # длина прогресс-бара

# Цифры 3x5: "#" - закрашено, "." - пусто, "/" - конец строки
DIGITS = {
    "0": "###/#.#/#.#/#.#/###", "1": ".#./##./.#./.#./###",
    "2": "###/..#/###/#../###", "3": "###/..#/###/..#/###",
    "4": "#.#/#.#/###/..#/..#", "5": "###/#../###/..#/###",
    "6": "###/#../###/#.#/###", "7": "###/..#/..#/..#/..#",
    "8": "###/#.#/###/#.#/###", "9": "###/#.#/###/..#/###",
    ":": "./#/././#/.",
}


def color(text, t):
    """Красит текст: t=0 - розовый, t=1 - голубой."""
    r, g, b = (round(p + (q - p) * t) for p, q in zip(PINK, BLUE))
    return f"\033[38;2;{r};{g};{b}m{text}\033[0m"


def big(text):
    """Превращает '05:30' в 5 строк крупных цифр."""
    rows = zip(*(DIGITS[ch].split("/") for ch in text))
    return [" ".join(part.replace("#", "██").replace(".", "  ") for part in row) for row in rows]


def ask_minutes():
    while True:
        try:
            minutes = float(input("Сколько минут? (Enter = 5): ").replace(",", ".") or 5)
            if minutes > 0:
                return minutes
        except ValueError:
            pass
        print("  Введите число больше нуля, например 25 или 0.5")


def alarm():
    try:
        import winsound
        winsound.PlaySound(r"C:\Windows\Media\Alarm05.wav", winsound.SND_FILENAME)
    except ImportError:  # не Windows - обычный звонок терминала
        print("\a", end="")


def draw(left, total):
    done = 1 - left / total                       # сколько уже прошло (0..1)
    digits = big(f"{left // 60:02d}:{left % 60:02d}")
    filled = round(BAR * done)
    bar = "".join(color("█", i / BAR) for i in range(filled)) + "░" * (BAR - filled)

    lines = ["", "  " + color("⏱  ТАЙМЕР", 0.5), ""]
    lines += ["  " + color(row, i / 4) for i, row in enumerate(digits)]  # цвет меняется сверху вниз
    lines += ["", f"  {bar} {color(f'{done:.0%}', done)}"]
    if left == 0:
        lines += ["", "  " + color("★  ВРЕМЯ ВЫШЛО!  ★", 0.5)]
    # \033[H - курсор в начало экрана, чтобы рисовать поверх без мигания
    print("\033[H" + "\033[K\n".join(lines) + "\033[K\033[J", flush=True)


total = int(ask_minutes() * 60)
end = time.monotonic() + total
print("\033[2J\033[?25l")  # очистить экран и спрятать курсор
try:
    while True:
        left = max(0, round(end - time.monotonic()))
        draw(left, total)
        if left == 0:
            alarm()
            break
        time.sleep(0.2)
except KeyboardInterrupt:
    print("\n  Отменено.")
finally:
    print("\033[?25h")  # вернуть курсор
