@echo off & start "" pythonw -x "%~f0" & exit /b
# Таймер-свеча. Двойной клик, ввести минуты. Одна свеча горит 60 минут.
# Левая кнопка мыши: перетащить свечу. Правая: сколько осталось и закрыть.
# Первая строка запускает pythonw на этом же файле, дальше обычный Python-код.
import math
import random
import sys
import time
import tkinter as tk
from tkinter import messagebox, simpledialog

BURN = 3600         # одна свеча горит 3600 секунд, то есть час
FRAME_MS = 33       # новый кадр каждые 33 мс (около 30 кадров в секунду)
KEY = "#010101"     # этот цвет Windows делает прозрачным
SMOKE_SEC = 3       # сколько секунд идёт дымок после того, как свеча погасла

WAX, WAX_SHADE, WAX_TOP = "#f6ead2", "#e2cfa8", "#fff6df"
PLATE, PLATE_SHADE = "#a0d7ff", "#7fb8e0"  # блюдце под свечой: светло-голубое
FLAME = ("#ff7b00", "#ffb400", "#fff3b0")  # пламя: снаружи оранжевое, внутри светло-жёлтое


def flame(c, cx, y, size, sway, color):
    """Одно пламя-капля. y - основание, size - высота, sway - наклон вершины вбок."""
    w = size * 0.22
    c.create_polygon(
        cx - w * 0.8, y - size * 0.1, cx - w, y - size * 0.4, cx + sway, y - size,
        cx + w, y - size * 0.4, cx + w * 0.8, y - size * 0.1, cx, y + size * 0.04,
        fill=color, outline="", smooth=True)


def candle(c, cx, H, height, lit, t):
    """Рисует одну свечу: блюдце, воск, фитиль и (если горит) пламя."""
    base = H * 0.94                                  # низ воска
    bw = H * 0.24                                    # ширина свечи
    top = base - height
    # блюдце
    c.create_oval(cx - H * 0.22, base - H * 0.03, cx + H * 0.22, base + H * 0.06, fill=PLATE_SHADE, outline="")
    c.create_oval(cx - H * 0.22, base - H * 0.05, cx + H * 0.22, base + H * 0.03, fill=PLATE, outline="")
    # воск: основа, тень справа и блестящий верх
    c.create_rectangle(cx - bw / 2, top, cx + bw / 2, base, fill=WAX, outline="")
    c.create_rectangle(cx + bw * 0.2, top, cx + bw / 2, base, fill=WAX_SHADE, outline="")
    c.create_oval(cx - bw / 2, top - H * 0.025, cx + bw / 2, top + H * 0.025, fill=WAX_TOP, outline="")
    if lit and height > H * 0.2:                     # стёкший воск сбоку
        drip = min(H * 0.12, height * 0.5)
        c.create_rectangle(cx - bw / 2, top, cx - bw / 2 + H * 0.04, top + drip, fill=WAX_TOP, outline="")
        c.create_oval(cx - bw / 2, top + drip - H * 0.02, cx - bw / 2 + H * 0.04, top + drip + H * 0.02,
                      fill=WAX_TOP, outline="")
    # фитиль
    wick = top - H * 0.05
    c.create_line(cx, top, cx, wick, fill="#3a3030", width=max(2, H // 45))
    if not lit:
        return
    # пламя колышется: размер и наклон меняются каждый кадр
    flick = 1 + 0.07 * math.sin(t * 11) + 0.05 * math.sin(t * 17 + 1) + random.uniform(-0.03, 0.03)
    sway = H * 0.03 * math.sin(t * 6.5) + random.uniform(-1, 1) * H * 0.005
    size = H * 0.30 * flick
    flame(c, cx, wick + H * 0.01, size, sway, FLAME[0])
    flame(c, cx, wick + H * 0.01, size * 0.75, sway * 0.8, FLAME[1])
    flame(c, cx, wick + H * 0.01, size * 0.5, sway * 0.5, FLAME[2])


def smoke(c, cx, y, H, p, t):
    """Струйка дыма над погасшей свечой. p идёт от 0 до 1.5 и по пути дымок поднимается и тает."""
    s0, s1 = max(0, p - 0.5), min(p, 1.0)
    if s1 - s0 < 0.02:
        return
    points = []
    for k in range(13):
        u = s0 + (s1 - s0) * k / 12
        points += [cx + H * 0.06 * u * math.sin(u * 9 + t * 2), y - u * H * 0.55]
    c.create_line(*points, fill="#b8b8c8", width=max(2, H // 40), smooth=True)


def draw_scene(c, H, slot, parts, elapsed, t):
    """Рисует все свечи. elapsed - секунд с запуска, t - любое растущее время для колыханий."""
    total = sum(parts)
    c.delete("all")
    for i, dur in enumerate(parts):
        cx = slot * i + slot // 2
        spent = elapsed - i * BURN                    # сколько секунд эта свеча уже горит
        left = 1 - min(max(spent / dur, 0), 1)        # доля воска, которая осталась (от 1 до 0)
        full = H * 0.52 * max(0.3, dur / BURN)        # высота целой свечи (последняя может быть короче)
        height = H * 0.05 + (full - H * 0.05) * left  # догорает до маленького огарка
        lit = 0 <= spent < dur and elapsed < total
        candle(c, cx, H, height, lit, t)
        if i == len(parts) - 1 and elapsed >= total:
            smoke(c, cx, H * 0.94 - height - H * 0.05, H, (elapsed - total) / (SMOKE_SEC / 1.5), t)


def work_area(root):
    """Область экрана без панели задач: (левый, верхний, правый, нижний край)."""
    if sys.platform == "win32":
        try:
            import ctypes
            from ctypes import wintypes
            rect = wintypes.RECT()
            ctypes.windll.user32.SystemParametersInfoW(48, 0, ctypes.byref(rect), 0)
            return rect.left, rect.top, rect.right, rect.bottom
        except Exception:
            pass
    return 0, 0, root.winfo_screenwidth(), root.winfo_screenheight()


def alarm(root):
    try:
        import winsound
        winsound.PlaySound(r"C:\Windows\Media\Alarm05.wav", winsound.SND_FILENAME | winsound.SND_ASYNC)
    except ImportError:
        root.bell()


def main():
    root = tk.Tk()
    root.withdraw()
    root.attributes("-topmost", True)
    answer = simpledialog.askstring("Свеча", "Сколько минут? (60 = одна свеча)", initialvalue="60", parent=root)
    try:
        total = max(1, int(float(answer.replace(",", ".")) * 60))
    except (AttributeError, ValueError):
        return  # нажали Отмена или ввели не число

    parts = [min(BURN, total - i * BURN) for i in range(math.ceil(total / BURN))]  # секунды на каждую свечу
    H = root.winfo_screenheight() // 12              # высота свечи: 1/12 экрана
    slot = int(H * 0.55)                              # сколько места занимает одна свеча по ширине
    left, top, right, bottom = work_area(root)

    root.overrideredirect(True)                       # окно без рамки
    root.geometry(f"{slot * len(parts)}x{H}+{right - slot * len(parts) - 30}+{bottom - H - 5}")
    root.configure(bg=KEY)
    try:
        root.attributes("-transparentcolor", KEY)     # прозрачный фон (работает в Windows)
    except tk.TclError:
        pass
    canvas = tk.Canvas(root, width=slot * len(parts), height=H, bg=KEY, highlightthickness=0)
    canvas.pack()

    start = time.monotonic()
    state = {"x": 0, "y": 0, "rang": False}

    # перетаскивание левой кнопкой
    canvas.bind("<ButtonPress-1>", lambda e: state.update(x=e.x, y=e.y))
    canvas.bind("<B1-Motion>", lambda e: root.geometry(f"+{root.winfo_x() + e.x - state['x']}+{root.winfo_y() + e.y - state['y']}"))

    # правая кнопка: сколько осталось и закрыть
    menu = tk.Menu(root, tearoff=0)
    menu.add_command(label="", state="disabled")
    menu.add_separator()
    menu.add_command(label="Закрыть", command=root.destroy)

    def show_menu(event):
        rest = max(0, total - int(time.monotonic() - start))
        menu.entryconfig(0, label=f"Осталось: {rest // 3600}:{rest % 3600 // 60:02d}:{rest % 60:02d}")
        menu.tk_popup(event.x_root, event.y_root)
    canvas.bind("<ButtonPress-3>", show_menu)

    def tick():
        elapsed = time.monotonic() - start
        draw_scene(canvas, H, slot, parts, elapsed, elapsed)
        if elapsed >= total and not state["rang"]:
            state["rang"] = True
            alarm(root)
        root.after(FRAME_MS, tick)

    tick()
    root.deiconify()
    root.mainloop()


if __name__ == "__main__":
    try:
        main()
    except Exception:
        import traceback
        messagebox.showerror("Свеча", traceback.format_exc())
