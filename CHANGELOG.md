# Changelog AFK-Keyboard Webflasher

## 1.1.0 – 2026-11-28

### Geändert
- **Keine Unterordner mehr.** Alle Dateien liegen in einem Ordner (`esp32_*.bin`, `s3_*.bin`,
  `boot_app0.bin`), damit das Hochladen bei GitHub mit einem Mal klappt. `manifest.json`
  entsprechend angepasst, Adressen unverändert.
- **`boot_app0.bin` liegt jetzt bei.** Die offizielle Datei aus dem arduino-esp32-Repository
  (8192 Byte). Sie muss nicht mehr im ESP32-Core gesucht werden.
- **Hilfsprogramm neu (`firmware-kopieren.ps1` v1.1):**
  - Start per Doppelklick über `firmware-kopieren.bat`. Die PowerShell-Sicherheitseinstellung
    muss nicht mehr geändert werden.
  - Ordner-Auswahlfenster statt Parameter. Man kann den Sketch-Ordner oder den `build`-Ordner
    wählen, gesucht wird rekursiv.
  - Das Board wird an der Chip-Kennung der Firmware erkannt (0 = ESP32, 9 = S3), `-Board` entfällt.
    Bei mehreren Exporten je Chip gewinnt der neueste.
  - Fehlen `bootloader.bin` oder `partitions.bin`, werden sie aus der `merged.bin` geschnitten
    (Bootloader ab 0x1000 bzw. 0x0 bis 0x8000, Partitionstabelle 0x8000–0x9000).
  - Fehler erscheinen rot im Fenster, das Fenster bleibt bis Enter offen.
  - Die Versionssuche in `AFK_Keyboard.ino` geht bis zu 3 Ordnerebenen nach oben.
  - Nur ASCII im Skript, Windows-Zeilenenden (CRLF). Damit läuft es unter Windows PowerShell 5.1.
- `README.md` neu geschrieben.

### Getestet
- Skript mit PowerShell 7.4 (Linux) und nachgebauten Exporten getestet: WROOM-32 mit Einzeldateien,
  S3 nur mit `merged.bin`, leerer Ordner (Fehlermeldung). Dateien und Version korrekt, die
  App-Datei ist byte-identisch.
- **Nicht getestet:** Windows PowerShell 5.1 und das Ordner-Auswahlfenster (WinForms), echtes
  Flashen.

## 1.0.0 – 2026-11-28

### Neu
- `index.html`: Installationsseite mit ESP Web Tools **10.4.0** (fest eingebunden über unpkg).
  Deutsche Texte, eigener Button, Hinweise für Browser ohne Web Serial und für Seiten ohne HTTPS,
  Anleitung, Fehlerhilfe. Die Firmware-Version wird aus `manifest.json` angezeigt.
- `manifest.json`: Builds für `ESP32` und `ESP32-S3`, jeweils mit Bootloader, Partitionstabelle,
  `boot_app0` und App als Einzeldateien. NVS wird nicht überschrieben, die Einstellungen bleiben
  beim Update ohne Löschen erhalten.
  - `new_install_prompt_erase: true`: Bei jeder Installation fragt die Seite, ob gelöscht werden soll.
  - `new_install_improv_wait_time: 0`: Die Firmware spricht kein Improv-Serial, daher keine Wartezeit.
- `firmware-kopieren.ps1`: Sortiert die Export-Dateien ein, prüft die Chip-Kennung (0 bzw. 9),
  kopiert `boot_app0.bin` aus dem ESP32-Core und trägt `FW_VERSION` aus dem Sketch in
  `manifest.json` ein.
- `README.md`: Bauen, Veröffentlichen auf GitHub Pages, lokales Testen.

### Getestet
- `manifest.json` als JSON validiert. Feldnamen und Chip-Bezeichnungen mit der Typdefinition von
  esp-web-tools 10.4.0 abgeglichen (`const.d.ts`). Slot-Namen `activate`, `unsupported` und
  `not-allowed` im Paket geprüft.
- Seite in Chromium geladen: Installations-Button wird registriert und angezeigt, keine
  Konsolenfehler.
- **Nicht getestet:** echtes Flashen auf Hardware und das PowerShell-Skript (hier kein Windows
  bzw. PowerShell verfügbar).
