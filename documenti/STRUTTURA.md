# Karaoke Studio – Struttura del codice e delle cartelle

Programma per Windows che toglie la voce da canzoni e video, cambia tonalità e velocità,
riequilibra il suono e salva la base, la voce o un video karaoke.
Scritto in Python, distribuito come `.exe` creato con PyInstaller.

> **Qualità di riferimento** – Le impostazioni predefinite (**Demucs + Volume uniforme
> "Forte" + equalizzatore automatico**) sono state approvate all'ascolto il 19/10/2026.
> Il suono che producono è salvato in `test/dati/`. Prima di distribuire qualsiasi modifica,
> lancia il test di qualità (vedi §6): deve rispondere **SUONO INVARIATO ✓**.

---

## 1. Dove sta ogni cosa

Come nei normali programmi Windows, progetto, programma installato e dati sono separati:

| Cosa | Dove |
|---|---|
| **Progetto** (questa cartella) | `%USERPROFILE%\Progetti\Karaoke Studio\` |
| **Programma installato** | `%LOCALAPPDATA%\Programs\Karaoke Studio\`, con i collegamenti nel menu Start e sul desktop |
| **Modelli scaricati** | vedi §4 |

## 2. Il codice: un file per ogni compito

```
Karaoke Studio\
├── karaoke_studio.py              avvio: apre la finestra (o l'autotest)
├── karaoke\
│   ├── impostazioni.py            ★ TUTTI i valori regolabili, in un posto solo
│   ├── elaborazione.py            ★ la "ricetta": i passaggi di "Elabora", in ordine
│   ├── autotest.py                prova automatica completa (anche dell'.exe)
│   │
│   ├── audio\                     LAVORAZIONI DEL SUONO (non sanno nulla della finestra)
│   │   ├── file_audio.py          leggere/salvare audio, leggere l'audio dei video
│   │   ├── separazione_mdx.py     togliere la voce con MDX-Net (ONNX, senza PyTorch)
│   │   ├── separazione_demucs.py  togliere la voce con Demucs (PyTorch)
│   │   ├── volume.py              "Volume uniforme": riempire i cali di volume
│   │   ├── equalizzatore.py       bassi / medi / alti, anche in automatico
│   │   ├── tonalita.py            cambio di tonalità e velocità
│   │   └── video.py               creare il video karaoke
│   │
│   └── interfaccia\               LA FINESTRA
│       ├── finestra.py            collega i due pannelli, lancia i lavori lunghi
│       ├── pannello_impostazioni.py   colonna sinistra (file, voce, tonalità, Elabora)
│       ├── pannello_risultato.py      colonna destra (anteprima, equalizzatore, Scarica)
│       ├── lettore.py             riproduce l'anteprima
│       ├── forma_onda.py          la forma d'onda cliccabile
│       ├── stile.py               colori e pulsanti riutilizzati
│       └── testi.py               testi mostrati all'utente, nomi dei file salvati
│
├── test\
│   ├── test_qualita.py            ★ controlla che il suono non sia cambiato
│   └── dati\                      estratto di prova e suono di riferimento approvato
│
├── risorse\
│   └── icona.ico                  icona dell'app
├── documenti\
│   └── STRUTTURA.md               questo documento
├── strumenti\
│   ├── crea_programma.bat         ★ crea il programma e l'installer (vedi §7)
│   ├── karaoke_studio.spec        ricetta dell'.exe (PyInstaller)
│   ├── installer.iss              ricetta dell'installer (Inno Setup)
│   └── prepara_ambiente.bat       installa le librerie Python in .venv
│
├── requirements.txt               librerie Python necessarie
├── Avvia Karaoke Studio.bat       avvio dal codice, senza .exe (installa tutto la 1ª volta)
│
│   Solo sul PC, non su GitHub:
├── .venv\                         ambiente Python con le librerie
├── build\, dist\                  file di lavoro e programma creati da crea_programma.bat
└── archivio\                      vecchie copie del codice e audio di prova
```

**Da dove cominciare a leggere:** `impostazioni.py` → `elaborazione.py` → i file in `audio\`.
L'interfaccia si legge per ultima. Ogni file inizia con una spiegazione di cosa fa.

### La regola principale: audio e finestra sono separati

```
   interfaccia\  ──usa──►  elaborazione.py  ──usa──►  audio\
   (cosa vede l'utente)    (in che ordine)            (come si lavora il suono)
```

- I file in `audio\` ricevono e restituiscono **array numpy** di forma `(2, campioni)`:
  stereo, 44 100 campioni al secondo, valori tra −1 e 1. Non aprono finestre.
- `elaborazione.py` non conosce la finestra: per questo lo usa anche il test di qualità.
- L'interfaccia non fa calcoli sul suono: raccoglie le scelte e mostra i risultati.

## 3. Cosa succede quando si preme "Elabora" (`elaborazione.py`)

```
file audio/video
   │ 1. lettura                             audio/file_audio.py
   ▼
originale ──► 2. separazione IA ──► base + voce        audio/separazione_*.py
                    │   (la separazione resta in memoria: cambiando solo tonalità,
                    │    velocità o volume non viene rifatta)
                    ▼
              3. volume uniforme (base)      audio/volume.py
                    ▼
              4. tonalità e velocità         audio/tonalita.py
                    ▼
              5. equalizzatore automatico    audio/equalizzatore.py
                    ▼
              Risultato ──► anteprima ──► Salva base / voce / video karaoke
```

Le scelte dell'utente viaggiano in un oggetto **`Opzioni`**, il prodotto finale in un
oggetto **`Risultato`** (entrambi definiti in `elaborazione.py`).

### Come la finestra resta reattiva (`interfaccia/finestra.py`)

Elaborazione e salvataggio girano in un **thread** separato. Il thread non tocca la
finestra: manda messaggi in una coda (`"stato"`, `"fatto"`, `"salvato"`, `"annullato"`,
`"errore"`) che la finestra legge ogni 60 millisecondi.

## 4. Cartelle create dal programma sul PC

| Percorso | Contenuto |
|---|---|
| `%LOCALAPPDATA%\KaraokeStudio\models\` | Modello MDX-Net (circa 65 MB), scaricato al primo uso |
| `%USERPROFILE%\.cache\huggingface\hub\` | Modelli Demucs (circa 80 MB, più circa 320 MB per Demucs Pro), scaricati al primo uso |

## 5. Librerie usate

| Libreria | A cosa serve |
|---|---|
| `onnxruntime` | Esegue il modello MDX-Net |
| `torch`, `demucs` | Motori Demucs |
| `pedalboard` | Audio in/out, tonalità (Rubber Band), filtri dell'equalizzatore, limitatore |
| `imageio-ffmpeg` | ffmpeg incluso: lettura dei video ed esportazione del video karaoke |
| `customtkinter`, `tkinterdnd2` | Interfaccia grafica e trascinamento dei file |
| `sounddevice` | Ascolto dell'anteprima |
| `numpy` | Calcoli sull'audio |

## 6. Test

Dalla cartella del progetto, con l'ambiente Python installato:

```bat
.venv\Scripts\python.exe test\test_qualita.py
```

- Elabora 15 secondi di prova con le impostazioni predefinite, più un caso di controllo
  (MDX-Net, volume "Leggero", tonalità −2, velocità 90%). Ci vogliono circa 40 secondi.
- Confronta campione per campione con il suono approvato. Risponde **SUONO INVARIATO ✓**
  oppure dice quale traccia è cambiata e di quanto.
- Se un cambiamento del suono è **voluto** ed è stato **ascoltato e approvato**, il riferimento
  si aggiorna con `test\test_qualita.py --aggiorna`.

L'**autotest** prova invece tutta l'app (finestra, motori, equalizzatore, salvataggi):
`"Karaoke Studio.exe" --autotest C:\una\cartella` scrive `autotest.log` in quella cartella.

> Nota: `test\dati\estratto.flac` sono 15 secondi di un Inno ACR, usati solo per il test:
> non includere la cartella `test\dati` se condividi il codice pubblicamente.

## 7. Come creare il programma e l'installer

1. Aggiorna il numero di versione in `karaoke\__init__.py` (`VERSIONE`).
2. Lancia il test di qualità (§6).
3. Doppio clic su `strumenti\crea_programma.bat`: in circa 5 minuti crea nella cartella `dist\`
   - `Karaoke Studio\` – il programma pronto;
   - `KaraokeStudio-Setup-<versione>.exe` – l'installer da dare agli altri
     (serve [Inno Setup 6](https://jrsoftware.org/isinfo.php), gratuito).
4. Lancia l'autotest sul programma creato (§6), poi installa.

L'installer lavora solo per l'utente attuale, quindi non chiede la password di amministratore.
Installare una versione nuova sostituisce la precedente. Si disinstalla da
Impostazioni → App → App installate; i modelli Demucs restano, perché sono in una cartella
condivisa con altri programmi.

## 8. Cose da sapere

- **Smart App Control** di Windows blocca PyTorch. Se è attivo, l'app mostra solo MDX-Net.
- L'`.exe` **non è firmato**: sugli altri PC Windows può mostrare un avviso ("Esegui comunque").
- Tutto gira **sul processore**: una canzone di 4 minuti richiede circa 4–5 minuti con MDX-Net o Demucs, circa 18 con Demucs Pro.
- Demucs sposta la canzone di una frazione di secondo **casuale** prima di separarla, quindi
  due elaborazioni non sono identiche al bit (all'orecchio non si sente). Il test fissa il caso
  ("seme") per poter confrontare con precisione.
