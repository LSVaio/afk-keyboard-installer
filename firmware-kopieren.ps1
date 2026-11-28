<#
  AFK-Keyboard Webflasher: Firmware-Dateien einsammeln (Version 1.1)

  Start: Doppelklick auf "firmware-kopieren.bat" (im selben Ordner).
  Es oeffnet sich ein Ordner-Auswahlfenster: den Sketch-Ordner waehlen (der Ordner mit
  AFK_Keyboard.ino) - oder direkt dessen Unterordner "build".
  Das Board (ESP32 oder ESP32-S3) wird an der Firmware-Datei selbst erkannt.

  Vorher in der Arduino IDE: Board + Partition Scheme waehlen, dann
  "Sketch -> Kompilierte Binaerdatei exportieren".

  Ergebnis (alles in diesem Ordner, ohne Unterordner):
    esp32_app.bin, esp32_bootloader.bin, esp32_partitions.bin
    s3_app.bin,    s3_bootloader.bin,    s3_partitions.bin
    (boot_app0.bin liegt schon bei) + Version in manifest.json
#>
param([string]$SketchDir = "")
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Pick-Folder {
  Add-Type -AssemblyName System.Windows.Forms
  $d = New-Object System.Windows.Forms.FolderBrowserDialog
  $d.Description = "Sketch-Ordner mit AFK_Keyboard.ino waehlen (darin liegt der Ordner 'build')"
  $d.ShowNewFolderButton = $false
  if ($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $d.SelectedPath }
  return $null
}

function Get-Slice([byte[]]$data, [int]$from, [int]$to) {
  if ($data.Length -lt $to) { throw "merged.bin ist zu kurz ($($data.Length) Byte)" }
  $out = New-Object byte[] ($to - $from)
  [Array]::Copy($data, $from, $out, 0, $to - $from)
  return , $out
}

function Copy-Board([string]$dir) {
  # Alle App-Dateien (*.ino.bin, ohne merged/bootloader/partitions) unterhalb des Ordners suchen
  $apps = Get-ChildItem -Path $dir -Recurse -File -Filter '*.ino.bin' -ErrorAction SilentlyContinue |
          Where-Object { $_.Name -notmatch '\.(merged|bootloader|partitions)\.bin$' }
  if (-not $apps) {
    throw "Keine Datei '*.ino.bin' unter '$dir' gefunden. In der Arduino IDE 'Sketch -> Kompilierte Binaerdatei exportieren' ausfuehren und den Sketch-Ordner waehlen."
  }
  $done = @{}
  foreach ($app in ($apps | Sort-Object LastWriteTime -Descending)) {
    $bytes = [System.IO.File]::ReadAllBytes($app.FullName)
    if ($bytes.Length -lt 16 -or $bytes[0] -ne 0xE9) { Write-Host "uebersprungen (keine ESP32-Firmware): $($app.FullName)"; continue }
    $id = [int]$bytes[12] + 256 * [int]$bytes[13]
    # (kein switch: "continue" wuerde in PowerShell nur den switch verlassen, nicht die Schleife)
    if ($id -eq 0)     { $prefix = 'esp32'; $bootOff = 0x1000 }
    elseif ($id -eq 9) { $prefix = 's3';    $bootOff = 0x0 }
    else { Write-Host "uebersprungen (Chip-ID $id, weder ESP32 noch S3): $($app.FullName)"; continue }
    if ($done.ContainsKey($prefix)) { Write-Host "aelter, uebersprungen: $($app.FullName)"; continue }  # nur die neueste je Chip
    $done[$prefix] = $true

    $base   = $app.FullName.Substring(0, $app.FullName.Length - 4)   # ...\AFK_Keyboard.ino
    $boot   = "$base.bootloader.bin"
    $part   = "$base.partitions.bin"
    $merged = "$base.merged.bin"

    Copy-Item $app.FullName (Join-Path $here "${prefix}_app.bin") -Force

    if ((Test-Path $boot) -and (Test-Path $part)) {
      Copy-Item $boot (Join-Path $here "${prefix}_bootloader.bin") -Force
      Copy-Item $part (Join-Path $here "${prefix}_partitions.bin") -Force
      $quelle = 'Einzeldateien'
    } elseif (Test-Path $merged) {
      # Aus der merged.bin ausschneiden: Bootloader bis 0x8000, Partitionstabelle 0x8000-0x9000
      $m = [System.IO.File]::ReadAllBytes($merged)
      [System.IO.File]::WriteAllBytes((Join-Path $here "${prefix}_bootloader.bin"), (Get-Slice $m $bootOff 0x8000))
      [System.IO.File]::WriteAllBytes((Join-Path $here "${prefix}_partitions.bin"), (Get-Slice $m 0x8000 0x9000))
      $quelle = 'aus merged.bin'
    } else {
      throw "Neben '$($app.Name)' fehlen bootloader/partitions und merged.bin. Bitte erneut exportieren."
    }
    $chipName = @{ esp32 = 'ESP32-WROOM-32'; s3 = 'ESP32-S3' }[$prefix]
    Write-Host ("OK  {0,-15} <- {1}  ({2}, Stand {3})" -f $chipName, $app.DirectoryName, $quelle, $app.LastWriteTime)
  }
  if ($done.Count -eq 0) { throw "Keine passende Firmware gefunden." }
}

function Update-Version([string]$dir) {
  # AFK_Keyboard.ino im gewaehlten Ordner oder bis zu 3 Ebenen darueber suchen
  $d = Get-Item $dir
  for ($i = 0; $i -lt 4 -and $d; $i++) {
    $ino = Get-ChildItem -Path $d.FullName -Filter '*.ino' -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($ino) {
      $m = Select-String -Path $ino.FullName -Pattern 'FW_VERSION\s*=\s*"([^"]+)"' | Select-Object -First 1
      if ($m) {
        $ver = $m.Matches[0].Groups[1].Value
        $mf = Join-Path $here 'manifest.json'
        $json = [System.IO.File]::ReadAllText($mf)
        $json = [regex]::Replace($json, '"version"\s*:\s*"[^"]*"', ('"version": "' + $ver + '"'))
        [System.IO.File]::WriteAllText($mf, $json, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "manifest.json: Version $ver"
      }
      return
    }
    $d = $d.Parent
  }
  Write-Host "Hinweis: AFK_Keyboard.ino nicht gefunden, Version in manifest.json unveraendert."
}

try {
  do {
    $dir = $SketchDir
    if (-not $dir) { $dir = Pick-Folder }
    if (-not $dir) { Write-Host "Abgebrochen."; break }
    Write-Host ""
    Write-Host "Suche in: $dir"
    Copy-Board $dir
    Update-Version $dir
    $SketchDir = ""
    $again = Read-Host "Weiteres Board (anderen Sketch-Ordner) hinzufuegen? (j/n)"
  } while ($again -match '^[jJyY]')
  Write-Host ""
  Write-Host "Dateien im Webflasher-Ordner:"
  Get-ChildItem $here -Filter '*.bin' | ForEach-Object { Write-Host ("  {0,-22} {1,9:N0} Byte" -f $_.Name, $_.Length) }
} catch {
  Write-Host ""
  Write-Host "FEHLER: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""
Read-Host "Enter druecken zum Schliessen"
