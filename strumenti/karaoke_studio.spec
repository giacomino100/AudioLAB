# Ricetta di PyInstaller per creare "Karaoke Studio.exe".
# Si usa con strumenti\crea_programma.bat, non direttamente.
import os
import re

from PyInstaller.utils.hooks import collect_all, collect_submodules, copy_metadata
from PyInstaller.utils.win32.versioninfo import (FixedFileInfo, StringFileInfo, StringStruct,
                                                 StringTable, VarFileInfo, VarStruct,
                                                 VSVersionInfo)

PROGETTO = os.path.dirname(SPECPATH)
ICONA = os.path.join(PROGETTO, "risorse", "icona.ico")

with open(os.path.join(PROGETTO, "karaoke", "__init__.py"), encoding="utf-8") as f:
    VERSIONE = re.search(r'^VERSIONE = "([\d.]+)"', f.read(), re.M).group(1)

# Librerie che PyInstaller non trova per intero da solo
datas, binaries, hiddenimports = [(ICONA, "risorse")], [], []
for libreria in ("customtkinter", "demucs", "sounddevice", "_sounddevice_data", "pedalboard",
                 "onnxruntime", "imageio_ffmpeg", "tkinterdnd2"):
    d, b, h = collect_all(libreria)
    datas += d
    binaries += b
    hiddenimports += h
for libreria in ("demucs", "torch", "tqdm", "huggingface_hub", "imageio_ffmpeg"):
    datas += copy_metadata(libreria)
hiddenimports += collect_submodules("julius") + collect_submodules("karaoke")

# Quello che si legge in Proprietà → Dettagli del file .exe
numeri = tuple(int(n) for n in (VERSIONE.split(".") + ["0"] * 4)[:4])
versione_exe = VSVersionInfo(
    ffi=FixedFileInfo(filevers=numeri, prodvers=numeri),
    kids=[StringFileInfo([StringTable("041004B0", [
              StringStruct("FileDescription", "Karaoke Studio"),
              StringStruct("FileVersion", VERSIONE),
              StringStruct("ProductName", "Karaoke Studio"),
              StringStruct("ProductVersion", VERSIONE)])]),
          VarFileInfo([VarStruct("Translation", [0x0410, 1200])])])

a = Analysis([os.path.join(PROGETTO, "karaoke_studio.py")], pathex=[PROGETTO],
             binaries=binaries, datas=datas, hiddenimports=hiddenimports)
exe = EXE(PYZ(a.pure), a.scripts, [], exclude_binaries=True, name="Karaoke Studio",
          console=False, upx=False, icon=[ICONA], version=versione_exe)
COLLECT(exe, a.binaries, a.datas, upx=False, name="Karaoke Studio")
