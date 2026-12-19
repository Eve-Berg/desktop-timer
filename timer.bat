@echo off & chcp 65001 >nul & python -x "%~f0" & pause & exit /b
# Консольный таймер. Двойной клик, ввести минуты, нажать Enter.
# Первая строка запускает Python на этом же файле, дальше обычный Python-код.
import os, sys, time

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


def setup_window():
    """Ставит окно над панелью задач. В классической консоли ещё и подгоняет размер."""
    if sys.platform != "win32":
        return
    try:
        import ctypes
        from ctypes import wintypes
        user32, kernel32 = ctypes.windll.user32, ctypes.windll.kernel32
        kernel32.GetConsoleWindow.restype = wintypes.HWND
        user32.GetAncestor.restype = wintypes.HWND
        hwnd = kernel32.GetConsoleWindow()
        if os.environ.get("WT_SESSION"):
            # Windows Terminal: размер задаёт ярлык (--size), а настоящее окно - владелец скрытого окна консоли
            hwnd = user32.GetAncestor(hwnd, 3)
        else:
            os.system("mode con: cols=52 lines=16")  # классическая консоль: 52 символа, 16 строк
        work, win = wintypes.RECT(), wintypes.RECT()
        user32.SystemParametersInfoW(48, 0, ctypes.byref(work), 0)  # рабочая область без панели задач
        user32.GetWindowRect(hwnd, ctypes.byref(win))
        w, h = win.right - win.left, win.bottom - win.top
        x = work.right - w   # у правого края экрана; по центру: (work.left + work.right - w) // 2
        y = work.bottom - h  # прямо над панелью задач
        user32.SetWindowPos(hwnd, 0, x, y, 0, 0, 0x0001 | 0x0004)  # только сдвинуть, размер не менять
    except Exception:
        pass  # не получилось - окно просто останется где было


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


setup_window()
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
