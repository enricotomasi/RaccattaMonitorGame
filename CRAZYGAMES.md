# RaccattaMonitor | Basic Launch

## Materiale per il portale

- Build HTML5 in `../RaccattaMonitor-CrazyGames.zip` con `index.html` nella radice. I file sono anche in `../CrazyGames/`.
- Copertine e anteprime in `../Media/`. Caricarle separatamente dalla build.
- Modalità giocatore singolo, lingua inglese, orientamento landscape. Il video verticale è una ripresa ritagliata della stessa partita.
- Attivare **Progress Save** con **Data module** per il record `rm.best.v1`. Nessun login personalizzato, nessuna pubblicità per il Basic Launch.

### Description

It's your first day at the office and monitors are raining from the windows. Catch them with your umbrella and work your way from intern to CEO. Every five catches in a row boosts your multiplier, up to 5×. Gold screens double your points. Dodge the blue DV screens! Catching one or missing a safe screen costs you a staff badge. Lose your last badge and you're fired.

Catch a green screen, earn a promotion or land 15 catches in a row to recover a badge. Start with five badge slots and unlock a sixth when you reach Micromanager.

### Controls

Move with A and D, the left and right arrows, or the mouse. On a touchscreen, tap or drag to move. Press Space to start, pause or resume. Press M to toggle sound.

## Verifiche nel portale

1. Aprire Preview e controllare il download iniziale. Il limite è 50 MB e la soglia per la homepage mobile è 20 MB. La dimensione dello ZIP da sola non determina il download iniziale.
2. Verificare che il menu non generi eventi di gioco. Play e Resume devono emettere un solo gameplayStart. Pausa, cambio scheda e Game Over devono emettere gameplayStop.
3. Provare il mute della piattaforma e la persistenza del record dopo il ricaricamento. Verificare anche la partita ospite.
4. Provare Chrome ed Edge a 821×462 e 1366×768, poi touch su dispositivo reale a 800×450 prima di abilitare mobile. Controllare anche la ripresa audio.
5. Confermare i diritti di distribuzione di musica, font e immagini originali prima dell'invio.

## Misura locale della versione con badge

Con cache disabilitata e senza compressione HTTP aggiuntiva, il server ha inviato **10.450.708 byte** di contenuto prima del primo gameplayStart. Il totale comprende 9.331.566 byte per il motore compresso, 773.728 per il PCK, 335.143 per HTML, JavaScript e icona e 10.271 per i due worklet audio. Il browser ha riportato 10.440.437 byte di contenuto nel contesto principale. I due worklet risultano nei log del server. Il totale esclude le intestazioni HTTP e l'SDK esterno, per cui il browser non espone la dimensione.

## Musica e caricamento della versione con badge

Nel test del 13 dicembre 2026 il primo gameplayStart è stato emesso alle 16:27:51.926 UTC e il server ha finito di inviare music.mp3 alle 16:27:52.479 UTC. I primi 12 secondi del brano sono nel PCK. La riproduzione parte con Play. Con audio abilitato il gioco richiede il file completo dopo gameplayStart, senza aspettare il secondo monitor. Alla fine dell'estratto prosegue dal secondo 12. Se la rete è lenta ripete l'estratto in attesa del brano. Quando il brano è disponibile, le partite successive lo usano direttamente.

Per ripetere la misura eseguire `node tests/serve.cjs` e aprire http://127.0.0.1:8194/?measure=1. Premere Play e confrontare il messaggio RM gameplayStart nella console con i file e gli orari stampati dal server. La misura ufficiale resta quella del portale CrazyGames.

## Difficoltà

Si parte con cinque badge. Una promozione, un verde e ogni serie di 15 prese consecutive restituiscono ciascuno un badge, entro il limite attivo. La promozione a Micromanager sblocca il sesto posto prima di assegnare il bonus. I verdi diventano più rari da questo grado. I DV schivati non interrompono la serie. Colpirne uno azzera la serie e revoca un badge. Il primo DV è il settimo monitor.

Intern inizia con un monitor ogni 1,65 secondi e spostamenti di massimo 210 pixel. Dopo Team Lead arriva Micromanager a 650 punti. Il ritmo sale a un monitor ogni 0,85 secondi e servono altri 900 punti per Manager. Le soglie e le velocità sono in shift.gd.

## Sviluppo

Aprire `project.godot` con Godot 4.5.1 standard e template Web corrispondenti. La scena principale è `game.tscn`. Le vecchie scene di avvio, HUD e Game Over rimangono in archivio nel progetto, fuori dalla build CrazyGames.

Da PowerShell nella cartella del progetto, con Godot e Node disponibili, eseguire

```powershell
godot --headless --script tests/check.gd
godot --headless --script tests/round.gd
node tests/portal.cjs
./build-crazygames.ps1 -Godot ../tools451/Godot_v4.5.1-stable_win64_console.exe
```

Usare lo script completo con Node e FFmpeg per esportare, comprimere il motore, convertire la musica e includere il bridge JavaScript. La build CrazyGames richiede un browser con DecompressionStream gzip. L'opzione -PackageOnly ricrea lo ZIP a partire dalla cartella CrazyGames già elaborata. Gli altri preset non caricano l'SDK. Il record fuori da CrazyGames usa user://best_v1.txt.

Per rigenerare il materiale promozionale con Godot e FFmpeg eseguire

```powershell
godot --resolution 160x90 --audio-driver Dummy --fixed-fps 30 --script tests/media.gd
./tests/encode.ps1 -FFmpeg ./tools451/package/ffmpeg.exe
```

La registrazione simula i comandi nella scena di gioco a velocità reale e salva i fotogrammi intermedi in `../tools451/frames/`.

[Requisiti tecnici](https://docs.crazygames.com/requirements/technical/) · [Gameplay](https://docs.crazygames.com/requirements/gameplay/) · [Data](https://docs.crazygames.com/sdk/data/) · [Copertine e video](https://docs.crazygames.com/requirements/game-covers/)
