"""Локальный таймер обратного отсчёта. Только стандартная библиотека.
Запуск: python timer.py
"""
import subprocess
import sys
import tkinter as tk


def beep(root):
    try:
        if sys.platform.startswith("win"):
            import winsound
            for _ in range(3):
                winsound.Beep(1000, 300)
        elif sys.platform == "darwin":
            subprocess.Popen(["afplay", "/System/Library/Sounds/Glass.aiff"])
        else:
            root.bell()
    except Exception:
        root.bell()


class Timer:
    def __init__(self, root):
        self.root = root
        self.left = 0
        self.running = False
        root.title("Таймер")
        root.attributes("-topmost", True)  # поверх всех окон
        root.resizable(False, False)

        self.label = tk.Label(root, text="00:00:00", font=("Consolas", 40), padx=20, pady=10)
        self.label.pack()

        row = tk.Frame(root)
        row.pack()
        self.h, self.m, self.s = (tk.Spinbox(row, from_=0, to=99 if i == 0 else 59, width=3,
                                             font=("Consolas", 16), format="%02.0f")
                                  for i in range(3))
        for w, t in zip((self.h, self.m, self.s), ("ч", "мин", "сек")):
            w.pack(side="left", padx=(8, 0))
            tk.Label(row, text=t).pack(side="left")
        self.m.delete(0, "end"); self.m.insert(0, "05")

        btns = tk.Frame(root)
        btns.pack(pady=10)
        self.start_btn = tk.Button(btns, text="Старт", width=8, command=self.toggle)
        self.start_btn.pack(side="left", padx=4)
        tk.Button(btns, text="Сброс", width=8, command=self.reset).pack(side="left", padx=4)

    def toggle(self):
        if self.running:  # пауза
            self.running = False
            self.start_btn.config(text="Продолжить")
            return
        if self.left <= 0:
            try:
                self.left = (int(self.h.get()) * 3600 + int(self.m.get()) * 60 + int(self.s.get()))
            except ValueError:
                return
            if self.left <= 0:
                return
        self.running = True
        self.start_btn.config(text="Пауза")
        self.tick()

    def tick(self):
        if not self.running:
            return
        self.show()
        if self.left <= 0:
            self.running = False
            self.start_btn.config(text="Старт")
            self.label.config(fg="red")
            beep(self.root)
            return
        self.left -= 1
        self.root.after(1000, self.tick)

    def show(self):
        h, r = divmod(self.left, 3600)
        m, s = divmod(r, 60)
        self.label.config(text=f"{h:02d}:{m:02d}:{s:02d}")

    def reset(self):
        self.running = False
        self.left = 0
        self.label.config(text="00:00:00", fg="black")
        self.start_btn.config(text="Старт")


if __name__ == "__main__":
    root = tk.Tk()
    Timer(root)
    root.mainloop()
