@echo off & chcp 65001 >nul & python -x "%~f0" & pause & exit /b
# ============================================================
#  timer.bat - консольный таймер обратного отсчёта
#  Запуск: двойной клик по файлу, ввести минуты, нажать Enter.
#  Требуется: Python в PATH.
#  Как устроен файл: первая строка - команда для cmd, она запускает
#  Python на этом же файле (ключ -x пропускает первую строку),
#  всё остальное - обычный Python-код.
# ============================================================
import time

DEFAULT_MINUTES = 5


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
    """Системный звук 3 раза: Windows - winsound, Linux/macOS - первый найденный плеер, иначе bell."""
    import shutil
    import subprocess
    import sys

    if sys.platform.startswith("win"):
        import winsound
        for _ in range(3):
            winsound.MessageBeep(winsound.MB_ICONEXCLAMATION)
            time.sleep(0.8)
        return

    players = [
        ["paplay", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"],
        ["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"],
        ["canberra-gtk-play", "-i", "alarm-clock-elapsed"],
        ["aplay", "-q", "/usr/share/sounds/alsa/Front_Center.wav"],
        ["afplay", "/System/Library/Sounds/Glass.aiff"],  # macOS
    ]
    for cmd in players:
        if shutil.which(cmd[0]):
            for _ in range(3):
                subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return
    for _ in range(3):  # запасной вариант - звонок терминала
        print("\a", end="", flush=True)
        time.sleep(0.5)


try:
    minutes = ask_minutes()
    print(f"\nТаймер запущен: {minutes:g} мин. Для отмены нажмите Ctrl+C.\n")
    end = time.monotonic() + int(minutes * 60)  # считаем по часам, а не по sleep
    while True:
        left = max(0, round(end - time.monotonic()))
        h, rest = divmod(left, 3600)
        m, s = divmod(rest, 60)
        # \r возвращает курсор в начало строки - отсчёт обновляется на месте
        print(f"\r  Осталось: {h:02d}:{m:02d}:{s:02d}  ", end="", flush=True)
        if left == 0:
            break
        time.sleep(0.2)
    print("\n\n  Время вышло!")
    alarm()
except (KeyboardInterrupt, EOFError):
    print("\n\n  Отменено.")
