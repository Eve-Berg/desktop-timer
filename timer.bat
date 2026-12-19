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
    """Системный звук Windows (1 раз); на других ОС - обычный bell."""
    try:
        import winsound
        for _ in range(1):
            winsound.PlaySound(r"C:\Windows\Media\Alarm05.wav", winsound.SND_FILENAME)
            time.sleep(0.8)
    except ImportError:
        print("\a", end="")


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
