@echo off
chcp 65001 >nul
set "V=%LOCALAPPDATA%\KaraokeStudio\venv"
rem Questo file viene creato solo a installazione finita: se manca (prima volta, oppure
rem installazione interrotta a meta') l'installazione riparte da dove era arrivata.
set "FATTO=%V%\installazione_completa.txt"

rem Ambienti creati prima che esistesse questo controllo: se le librerie ci sono, vanno bene.
if not exist "%FATTO%" if exist "%V%\Scripts\pythonw.exe" (
  echo Controllo l'installazione di Karaoke Studio...
  "%V%\Scripts\python.exe" -c "import onnxruntime, customtkinter, pedalboard, sounddevice, numpy, demucs.api, imageio_ffmpeg, tkinterdnd2" >nul 2>nul && echo ok>"%FATTO%"
)

if not exist "%FATTO%" (
  echo Installazione di Karaoke Studio: qualche minuto di pazienza...
  if not exist "%V%\Scripts\pip.exe" (
    python -m venv "%V%" || (echo Python non trovato. Installalo da python.org & pause & exit /b 1)
  )
  "%V%\Scripts\python.exe" -m pip install --upgrade pip
  "%V%\Scripts\python.exe" -m pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu || (echo Installazione non riuscita: riavvia questo file per riprovare & pause & exit /b 1)
  "%V%\Scripts\python.exe" -m pip install -r "%~dp0requirements.txt" || (echo Installazione non riuscita: riavvia questo file per riprovare & pause & exit /b 1)
  echo ok>"%FATTO%"
)
start "" "%V%\Scripts\pythonw.exe" "%~dp0karaoke_studio.py"
