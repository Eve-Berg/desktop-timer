@echo off
chcp 65001 >nul
REM ============================================================
REM  Создаёт ярлык Timer.lnk с иконкой-секундомером рядом с timer.bat.
REM  Запуск: двойной клик. Файлы timer.bat, timer.ico и этот
REM  скрипт должны лежать в одной папке.
REM  Готовый ярлык можно перетащить на рабочий стол или закрепить
REM  на панели задач (правая кнопка -> Закрепить).
REM ============================================================
set "DIR=%~dp0"

if not exist "%DIR%timer.bat" echo Не найден timer.bat рядом с этим файлом.& pause & exit /b
if not exist "%DIR%timer.ico" echo Не найден timer.ico рядом с этим файлом.& pause & exit /b

powershell -NoProfile -ExecutionPolicy Bypass -Command "$s = (New-Object -ComObject WScript.Shell).CreateShortcut('%DIR%Timer.lnk'); $s.TargetPath = '%DIR%timer.bat'; $s.WorkingDirectory = '%DIR%'; $s.IconLocation = '%DIR%timer.ico'; $s.Description = 'Console timer'; $s.Save()"

if exist "%DIR%Timer.lnk" (
    echo Готово: ярлык Timer.lnk создан.
) else (
    echo Не получилось создать ярлык.
)
pause
