@echo off
chcp 65001 >nul
REM ============================================================
REM  Создаёт ярлык Timer.lnk с иконкой-секундомером рядом с timer.bat.
REM  Ярлык открывает таймер в НОВОМ окне Windows Terminal размером
REM  52 символа на 16 строк. Над панелью задач окно ставит сам таймер.
REM  Запуск: двойной клик. Файлы timer.bat, timer.ico и этот
REM  скрипт должны лежать в одной папке.
REM  Готовый ярлык можно перетащить на рабочий стол или закрепить
REM  на панели задач (правая кнопка, Закрепить).
REM ============================================================
set "DIR=%~dp0"
set "WT=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"

if not exist "%DIR%timer.bat" echo Не найден timer.bat рядом с этим файлом.& pause & exit /b
if not exist "%DIR%timer.ico" echo Не найден timer.ico рядом с этим файлом.& pause & exit /b
if not exist "%WT%" echo Не найден Windows Terminal ^(wt.exe^).& pause & exit /b

powershell -NoProfile -Command "$q = [char]34; $s = (New-Object -ComObject WScript.Shell).CreateShortcut('%DIR%Timer.lnk'); $s.TargetPath = '%WT%'; $s.Arguments = '--size 52,16 -w new cmd.exe /c ' + $q + '%DIR%timer.bat' + $q; $s.WorkingDirectory = '%DIR%'; $s.IconLocation = '%DIR%timer.ico'; $s.Description = 'Console timer'; $s.Save()"

if exist "%DIR%Timer.lnk" (
    echo Готово: ярлык Timer.lnk создан. Запускай таймер через него.
) else (
    echo Не получилось создать ярлык.
)
pause
