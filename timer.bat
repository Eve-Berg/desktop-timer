@echo off & chcp 65001 >nul & python -x "%~f0" %* & pause & exit /b
# ============================================================
#  timer.bat - консольный таймер обратного отсчёта
#  Использование:
#      timer.bat        - 5 минут (по умолчанию)
#      timer.bat 25     - 25 минут (можно дробные: 0.5 = 30 сек)
#  Требуется: Python в PATH.
#  Как устроен файл: первая строка - команда для cmd, она запускает
#  Python на этом же файле (ключ -x пропускает первую строку),
#  всё остальное - обычный Python-код.
# ============================================================
import sys
import time

# Минуты берём из аргумента, по умолчанию 5
try:
    minutes = float(sys.argv[1]) if len(sys.argv) > 1 else 5
except ValueError:
    sys.exit("Укажите время в минутах числом, например: timer.bat 25")

total = int(minutes * 60)
print(f"Таймер запущен: {minutes:g} мин. Для отмены нажмите Ctrl+C.\n")


def alarm():
    """Системный звук Windows (3 раза); на других ОС - обычный bell."""
    try:
        import winsound
        for _ in range(3):
            winsound.MessageBeep(winsound.MB_ICONEXCLAMATION)
            time.sleep(0.8)
    except ImportError:
        print("\a", end="")


try:
    end = time.monotonic() + total  # считаем по часам, а не по sleep - без накопления ошибки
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
except KeyboardInterrupt:
    print("\n\n  Отменено.")
