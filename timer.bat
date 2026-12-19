@echo off & chcp 65001 >nul & python -x "%~f0" & pause & exit /b
# Консольный таймер. Двойной клик -> ввести минуты -> Enter.
# Первая строка запускает Python на этом же файле, дальше обычный Python-код.
import os, time

os.system("")  # включает цвета в консоли Windows

GREEN = (80, 200, 130)    # благородный зелёный - времени больше половины
BLUE = (160, 215, 255)    # светло-голубой - осталось меньше половины
PINK = (255, 182, 213)    # светло-розовый - осталось меньше 20%
BAR = 40                  # длина прогресс-бара

# Цифры 3x5: "#" - закрашено, "." - пусто, "/" - конец строки
DIGITS = {
    "0": "###/#.#/#.#/#.#/###", "1": ".#./##./.#./.#./###",
    "2": "###/..#/###/#../###", "3": "###/..#/###/..#/###",
    "4": "#.#/#.#/###/..#/..#", "5": "###/#../###/..#/###",
    "6": "###/#../###/#.#/###", "7": "###/..#/..#/..#/..#",
    "8": "###/#.#/###/#.#/###", "9": "###/#.#/###/..#/###",
    ":": "./#/././#/.",
}


def color(text, rgb):
    """Красит текст в цвет rgb = (R, G, B)."""
    return "\033[38;2;%d;%d;%dm%s\033[0m" % (*rgb, text)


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
    remaining = left / total                      # сколько времени осталось (1..0)
    tint = GREEN if remaining > 0.5 else BLUE if remaining > 0.2 else PINK
    filled = round(BAR * (1 - remaining))
    bar = color("█" * filled, tint) + "░" * (BAR - filled)

    lines = ["", "  " + color("⏱  ТАЙМЕР", tint), ""]
    lines += ["  " + color(row, tint) for row in big(f"{left // 60:02d}:{left % 60:02d}")]
    lines += ["", f"  {bar} {color(f'{1 - remaining:.0%}', tint)}"]
    if left == 0:
        lines += ["", "  " + color("★  ВРЕМЯ ВЫШЛО!  ★", tint)]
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
