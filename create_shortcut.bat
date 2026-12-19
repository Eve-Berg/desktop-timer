@echo off
chcp 65001 >nul
REM ============================================================
REM  Создаёт ярлык Timer.lnk с иконкой-секундомером рядом с timer.bat.
REM  Ярлык открывает таймер в КЛАССИЧЕСКОМ окне консоли (conhost),
REM  где работает подгонка размера окна и постановка над панелью задач.
REM  В Windows Terminal (Windows 11 по умолчанию) этого сделать нельзя.
REM  Запуск: двойной клик. Файлы timer.bat, timer.ico и этот
REM  скрипт должны лежать в одной папке.
REM  Готовый ярлык можно перетащить на рабочий стол или закрепить
REM  на панели задач (правая кнопка, Закрепить).
REM ============================================================
set "DIR=%~dp0"

if not exist "%DIR%timer.bat" echo Не найден timer.bat рядом с этим файлом.& pause & exit /b
if not exist "%DIR%timer.ico" echo Не найден timer.ico рядом с этим файлом.& pause & exit /b

powershell -NoProfile -ExecutionPolicy Bypass -Command "$q = [char]34; $s = (New-Object -ComObject WScript.Shell).CreateShortcut('%DIR%Timer.lnk'); $s.TargetPath = $env:windir + '\System32\conhost.exe'; $s.Arguments = 'cmd.exe /c ' + $q + $q + '%DIR%timer.bat' + $q + $q; $s.WorkingDirectory = '%DIR%'; $s.IconLocation = '%DIR%timer.ico'; $s.Description = 'Console timer'; $s.Save()"

if exist "%DIR%Timer.lnk" (
    echo Готово: ярлык Timer.lnk создан. Запускай таймер через него.
) else (
    echo Не получилось создать ярлык.
)
pause
