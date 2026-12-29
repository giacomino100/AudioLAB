@echo off
rem Avvia Karaoke Studio dal codice, senza .exe. La prima volta installa le librerie.
call "%~dp0strumenti\prepara_ambiente.bat"
if errorlevel 1 exit /b 1
start "" "%~dp0.venv\Scripts\pythonw.exe" "%~dp0karaoke_studio.py"
