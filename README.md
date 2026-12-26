# Desktop timers for Windows

Two small countdown timers written in Python. Each one is a single double-clickable `.bat` file,
so there is nothing to install apart from Python itself.

| File | What it is |
| --- | --- |
| `timer.bat` | A console timer with big colored digits and a progress bar |
| `candle.bat` | A burning-candle timer: one candle per hour, always on top of other windows |

![Candle timer preview](docs/candle-preview.png)

*The picture above is an illustrative render of the candle timer: the start, the second candle burning, and the end with a wisp of smoke.*

## Requirements

- Windows 10 or 11
- [Python 3](https://www.python.org/downloads/) available in `PATH` (the standard installer from python.org also includes `tkinter`, which the candle timer needs)

## Console timer (`timer.bat`)

Double-click `timer.bat`, type the number of minutes (fractions such as `0.5` work too) and press Enter.
An empty answer starts a 5-minute timer.

- Big digits and a progress bar are redrawn in place, without flicker.
- The color follows the time left: **green** (more than half), **light blue** (less than half) and **light pink** (less than 20%).
- When the time is up, `Alarm05.wav` from the Windows media folder is played.
- `Ctrl+C` cancels the timer.

### Window size and position

The window is placed in the bottom-right corner, just above the taskbar. This works best through a shortcut:

1. Keep `timer.bat`, `timer.ico`, `candle.bat`, `candle.ico` and `create_shortcut.bat` in one folder.
2. Run `create_shortcut.bat`. It creates `Timer.lnk` (stopwatch icon) and `Candle.lnk` (candle icon).
3. Start the timer through `Timer.lnk`. In Windows Terminal it opens a new window sized 52 x 16 characters.

If you start `timer.bat` directly, the window is still moved above the taskbar, but its size is left unchanged.

## Candle timer (`candle.bat`)

Double-click `candle.bat` and enter the number of minutes.

- One candle burns for 60 minutes. For 150 minutes you get three candles: two full ones and a half-size one.
- Candles burn one after another. The wax melts down to a stub, the flame flickers, and when time runs out the flame goes out, a little smoke rises and the alarm sounds.
- The window has no frame, a transparent background and stays on top of other windows. Its height is 1/12 of the screen height.
- Drag a candle with the left mouse button. The right mouse button shows the time left and a **Close** item.

The candle window has no console, so if something goes wrong the error is shown in a message box.

For a desktop icon, run `create_shortcut.bat` (see above): it also creates `Candle.lnk` with a candle icon.

## Customizing

Everything is plain Python inside the `.bat` files, so open them in any text editor.

| What | Where |
| --- | --- |
| Default time | `DEFAULT_MINUTES` / the `or 5` in `ask_minutes()` in `timer.bat` |
| Colors of the console timer | `GREEN`, `BLUE`, `PINK` at the top of `timer.bat` |
| Progress bar length | `BAR` in `timer.bat` |
| Window position (left or center instead of right) | the `x = ...` line in `setup_window()` in `timer.bat` |
| Window size | `--size 52,16` in `create_shortcut.bat` (Windows Terminal), `mode con: cols=52 lines=16` in `timer.bat` (classic console) |
| Alarm sound | the `Alarm05.wav` path in `alarm()` in both files |
| Minutes per candle | `BURN` (in seconds) in `candle.bat` |
| Candle colors | `WAX`, `PLATE`, `FLAME` in `candle.bat` |

## How the `.bat` + Python trick works

The first line of each file is a command for `cmd`: it starts Python on the same file with the `-x` flag, which makes Python skip that first line.
The rest of the file is normal Python code. After Python finishes, `exit /b` stops `cmd` before it can read any of the Python lines.

Because `cmd` never reads those lines, they can contain anything, but the comments at the top are kept free of characters such as `>`, `&` and `%` just in case.

## Notes

- Colors use 24-bit ANSI codes, which need Windows 10 or newer.
- Size and position of a Windows Terminal window cannot be set from inside a script, which is why the shortcut starts it with `wt --size`. The script then moves the real window above the taskbar.
- On Linux or macOS `timer.bat` can be run with `python3 -x timer.bat`. The alarm falls back to a terminal bell because the sound path is Windows-only.

## License

[MIT](LICENSE)
