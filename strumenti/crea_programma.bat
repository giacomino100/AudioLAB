@echo off
rem Crea il programma da distribuire, nella cartella dist del progetto:
rem   dist\Karaoke Studio\                    il programma pronto
rem   dist\KaraokeStudio-Setup-VERSIONE.exe   l'installer da dare agli altri
rem Il numero di versione si cambia in karaoke\__init__.py.
chcp 65001 >nul
for %%I in ("%~dp0..") do set "PROGETTO=%%~fI"
set "PY=%PROGETTO%\.venv\Scripts\python.exe"

call "%~dp0prepara_ambiente.bat"
if errorlevel 1 exit /b 1
"%PY%" -m pip install --quiet --disable-pip-version-check pyinstaller || (echo PyInstaller non installato & pause & exit /b 1)

echo [1/2] Creo il programma: circa 5 minuti...
"%PY%" -m PyInstaller --noconfirm --log-level WARN --workpath "%PROGETTO%\build" --distpath "%PROGETTO%\dist" "%~dp0karaoke_studio.spec" || (echo Creazione del programma non riuscita & pause & exit /b 1)

set "ISCC="
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC (
  echo Programma pronto in dist. Installer non creato: serve Inno Setup 6, da jrsoftware.org
  pause
  exit /b 0
)
echo [2/2] Creo l'installer...
"%ISCC%" /Qp "%~dp0installer.iss" || (echo Creazione dell'installer non riuscita & pause & exit /b 1)
echo Fatto: programma e installer sono nella cartella dist.
pause
exit /b 0
