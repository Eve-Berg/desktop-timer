@echo off
chcp 65001 >nul
REM ============================================================
REM  Создаёт два ярлыка рядом с файлами проекта:
REM    Timer.lnk  - консольный таймер (иконка timer.ico). Открывается
REM                 в новом окне Windows Terminal размером 52 x 16 символов.
REM                 Над панелью задач окно ставит сам таймер.
REM    Candle.lnk - таймер-свеча (иконка candle.ico).
REM  Запуск: двойной клик. Файлы timer.bat, timer.ico, candle.bat,
REM  candle.ico и этот скрипт должны лежать в одной папке.
REM  Готовые ярлыки можно перетащить на рабочий стол или закрепить
REM  на панели задач (правая кнопка, Закрепить).
REM ============================================================
set "DIR=%~dp0"
set "WT=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"

REM --- Timer.lnk ---
if not exist "%DIR%timer.bat" echo Пропускаю Timer.lnk: не найден timer.bat.
if not exist "%DIR%timer.ico" echo Пропускаю Timer.lnk: не найден timer.ico.
if not exist "%WT%" echo Пропускаю Timer.lnk: не найден Windows Terminal ^(wt.exe^).
if exist "%DIR%timer.bat" if exist "%DIR%timer.ico" if exist "%WT%" powershell -NoProfile -Command "$q = [char]34; $s = (New-Object -ComObject WScript.Shell).CreateShortcut('%DIR%Timer.lnk'); $s.TargetPath = '%WT%'; $s.Arguments = '--size 52,16 -w new cmd.exe /c ' + $q + '%DIR%timer.bat' + $q; $s.WorkingDirectory = '%DIR%'; $s.IconLocation = '%DIR%timer.ico'; $s.Description = 'Console timer'; $s.Save()"

REM --- Candle.lnk (WindowStyle = 7: окно cmd сворачивается и не мелькает) ---
if not exist "%DIR%candle.bat" echo Пропускаю Candle.lnk: не найден candle.bat.
if not exist "%DIR%candle.ico" echo Пропускаю Candle.lnk: не найден candle.ico.
if exist "%DIR%candle.bat" if exist "%DIR%candle.ico" powershell -NoProfile -Command "$s = (New-Object -ComObject WScript.Shell).CreateShortcut('%DIR%Candle.lnk'); $s.TargetPath = '%DIR%candle.bat'; $s.WorkingDirectory = '%DIR%'; $s.IconLocation = '%DIR%candle.ico'; $s.WindowStyle = 7; $s.Description = 'Candle timer'; $s.Save()"

echo.
if exist "%DIR%Timer.lnk" echo Готово: Timer.lnk
if exist "%DIR%Candle.lnk" echo Готово: Candle.lnk
pause
