@echo off
rem Prepara l'ambiente Python del progetto (cartella .venv). Se e' gia' pronto non fa nulla.
rem Lo usano "Avvia Karaoke Studio.bat" e crea_programma.bat: non serve lanciarlo a mano.
chcp 65001 >nul
for %%I in ("%~dp0..") do set "V=%%~fI\.venv"
rem Questo file viene creato solo a installazione finita: se manca (prima volta, oppure
rem installazione interrotta a meta') l'installazione riparte da dove era arrivata.
set "FATTO=%V%\installazione_completa.txt"
if exist "%FATTO%" exit /b 0

echo Installazione delle librerie di Karaoke Studio: qualche minuto di pazienza...
if not exist "%V%\Scripts\pip.exe" (
  python -m venv "%V%" || (echo Python non trovato. Installalo da python.org & pause & exit /b 1)
)
"%V%\Scripts\python.exe" -m pip install --upgrade pip
"%V%\Scripts\python.exe" -m pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu || (echo Installazione non riuscita: riprova & pause & exit /b 1)
"%V%\Scripts\python.exe" -m pip install -r "%~dp0..\requirements.txt" || (echo Installazione non riuscita: riprova & pause & exit /b 1)
echo ok>"%FATTO%"
exit /b 0
