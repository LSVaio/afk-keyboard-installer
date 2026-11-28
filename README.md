# AFK-Keyboard Webflasher

Installationsseite für den Browser (ESP Web Tools). Sie erkennt den Chip selbst (ESP32-WROOM-32
oder ESP32-S3) und flasht die passende Firmware. Funktioniert in **Chrome oder Edge am PC**.

**Alle Dateien liegen in einem einzigen Ordner, es gibt keine Unterordner.** So lassen sie sich
bei GitHub mit einem Mal hochladen.

## Inhalt

| Datei | Herkunft |
|---|---|
| `index.html`, `manifest.json` | Webflasher (liegen bei) |
| `boot_app0.bin` | liegt bei (offizielle Datei aus arduino-esp32) |
| `firmware-kopieren.bat` / `.ps1` | Hilfsprogramm zum Einsammeln der Firmware |
| `esp32_app.bin`, `esp32_bootloader.bin`, `esp32_partitions.bin` | erzeugt das Hilfsprogramm (WROOM-32) |
| `s3_app.bin`, `s3_bootloader.bin`, `s3_partitions.bin` | erzeugt das Hilfsprogramm (S3) |

Bei einem Update ohne Löschen bleiben WLAN und Tasten-Einstellungen erhalten, denn der Bereich mit
den Einstellungen wird nicht überschrieben.

## 1. Firmware bauen und einsammeln

1. **Arduino IDE:** Board wählen (Einstellungen siehe Kopf von `AFK_Keyboard.ino`), dann
   **Sketch → Kompilierte Binärdatei exportieren**. Das für beide Boards machen, jeweils mit dem
   Partitionsschema, das auf dem Gerät ist.
2. ZIP entpacken und im Ordner **`firmware-kopieren.bat` doppelklicken**.
3. Im Auswahlfenster den **Sketch-Ordner** wählen, also den Ordner, in dem `AFK_Keyboard.ino` liegt.
   Das Programm sucht darin nach dem Export und erkennt das Board selbst.
4. Frage „Weiteres Board?“ mit `j` beantworten und den Sketch-Ordner des anderen Boards wählen.
   Liegt der Export beider Boards im selben Sketch-Ordner, findet es beide auf einmal.
5. Am Ende listet es alle `.bin`-Dateien auf. Komplett sind es **7 Stück** (6 + `boot_app0.bin`).
   Die Version wird automatisch in `manifest.json` eingetragen.

Fehlen im Export die Dateien `…bootloader.bin` und `…partitions.bin`, schneidet das Programm sie
aus der `…merged.bin` heraus.

## 2. Auf GitHub Pages veröffentlichen

1. github.com → oben rechts **„+“ → „New repository“**. Name z. B. `afk-keyboard-installer`,
   **Public**, nichts weiter ankreuzen → **Create repository**.
2. Auf der leeren Repository-Seite auf den Link **„uploading an existing file“** klicken.
   Ist schon etwas im Repository: oberhalb der Dateiliste **„Add file ▾“ → „Upload files“**.
   Den Button gibt es nur bei ausreichend breitem Fenster.
3. Im Webflasher-Ordner **alles markieren** (Strg+A) und ins Browserfenster ziehen →
   **Commit changes**.
4. **Settings → Pages:** Source „Deploy from a branch“, Branch **main**, Ordner **/ (root)** → **Save**.
5. Nach 1–2 Minuten: `https://<dein-github-name>.github.io/afk-keyboard-installer/`

**Neue Version:** exportieren, `firmware-kopieren.bat` ausführen, dann bei GitHub
„Add file → Upload files“, die 6 `*_app/bootloader/partitions.bin` und `manifest.json`
hineinziehen → Commit. Gleichnamige Dateien werden überschrieben.

> Das Repository ist öffentlich. Bitte `AP_PASS` und `UPDATE_PASS` im Sketch ändern, sonst kann
> sie jeder aus der Firmware auslesen.

## Lokal testen (ohne GitHub)

```
python -m http.server 8000
```
im Webflasher-Ordner, dann in Chrome oder Edge `http://localhost:8000` öffnen. Ein Doppelklick auf
`index.html` funktioniert nicht.
