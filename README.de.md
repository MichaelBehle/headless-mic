<div align="center">

<img src="assets/icon.svg" width="140" alt="headless-mic logo">

<h1>headless-mic</h1>

<p>Dein iPhone. Dein Mikrofon. Kein Kabel.</p>

<p>
<img src="https://img.shields.io/badge/macOS-Native-007EC6" alt="macOS: Native">
<img src="https://img.shields.io/badge/Source-Open-3FA32F" alt="Source: Open">
<img src="https://img.shields.io/badge/Price-Free-8957E5" alt="Price: Free">
</p>

<p><a href="#installation">Installation</a> · <a href="#terminal">Terminal</a> · <a href="#so-funktioniert-es">So funktioniert es</a> · <a href="#fragen">Fragen</a> · <a href="#danke">Danke</a></p>

<img src="assets/banner.svg" width="100%" alt="Ein iPhone überträgt Ton ohne Kabel an einen Mac mini">

</div>

[English version](README.md)

## Über das Projekt

Am Mac mini steht ein iPhone normalerweise nur als Mikrofon bereit, solange es per Kabel verbunden ist. headless-mic hebt diese Einschränkung auf. Es läuft im Hintergrund und macht das iPhone kabellos verfügbar, als normales Eingabegerät von macOS in jeder App.

Ich bin an meinem eigenen Mac mini M4 auf dieses Problem gestoßen und habe mit Hilfe von [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) von [Tarek Wasfy](https://github.com/tarekwasfy01) eine Lösung gefunden. Der Quellcode ist offen und darf gerne genutzt, angepasst und [weiterentwickelt](CONTRIBUTING.md) werden.

## Installation

**Das wird gebraucht**

- Ein Mac ohne eingebaute Kamera und Mikrofon, zum Beispiel ein Mac mini, mit macOS 14.2 oder neuer
- Ein iPhone mit demselben Apple Account wie der Mac, WLAN und Bluetooth sind auf beiden Geräten an
- Das iPhone funktioniert per Kabel bereits als Mikrofon. Das bitte zuerst ausprobieren.

Eine fertige App zum Herunterladen folgt. Bis dahin wird sie mit wenigen Befehlen selbst gebaut. Programmierkenntnisse sind nicht nötig.

**1. Apples Kommandozeilen-Werkzeuge installieren**

Am Mac das Programm **Terminal** öffnen, diese Zeile einfügen und die Eingabetaste drücken:

```sh
xcode-select --install
```

Das Fenster bestätigen, das sich öffnet, und warten, bis die Installation fertig ist. Sind die Werkzeuge schon vorhanden, geht es mit Schritt 2 weiter.

**2. headless-mic installieren**

Diese Zeilen ins Terminal einfügen und die Eingabetaste drücken:

```sh
git clone https://github.com/MichaelBehle/headless-mic.git
cd headless-mic
zsh build.sh --install
```

Das baut die App **Headless Mic**, legt sie in den Ordner „Programme“ und schaltet sie ein.

**3. Kabel abziehen**

Das Kabel abziehen, das iPhone sperren und in der Nähe des Macs liegen lassen. **Headless Mic** im Ordner „Programme“ öffnen. Dort steht **Bereit**, sobald das iPhone verfügbar ist.

<img src="assets/app-de.png" width="420" alt="Headless Mic mit eingeschaltetem Schalter und dem Status Bereit">

**4. Mikrofon auswählen**

**Systemeinstellungen → Ton → Eingabe** öffnen und das iPhone auswählen. Manche Apps haben eine eigene Mikrofon-Einstellung. Dort ebenfalls das iPhone auswählen.

Fertig. Das Fenster kann geschlossen werden. Das Mikrofon bleibt an, auch wenn die App beendet wird, und startet bei jeder Anmeldung automatisch.

### Aktualisieren

Im Ordner `headless-mic`, der in Schritt 2 geladen wurde, ausführen:

```sh
git pull
zsh build.sh --install
```

### Entfernen

Den Schalter in der App ausschalten, dann **Headless Mic** und den geladenen Ordner `headless-mic` in den Papierkorb legen.

## Terminal

Der Befehl `headless-mic` gehört zur App und liegt unter `/Applications/Headless Mic.app/Contents/MacOS/headless-mic`.

| Befehl | Beschreibung |
|---|---|
| `headless-mic on` | Einschalten, sofort und bei jeder Anmeldung |
| `headless-mic off` | Ausschalten |
| `headless-mic status` | Aktuellen Zustand anzeigen, mit `--json` für Skripte |
| `headless-mic devices` | Alle Audiogeräte auflisten |
| `headless-mic level` | Eingangspegel des iPhones prüfen |

## So funktioniert es

macOS bietet ein kabelloses iPhone nur an, wenn der Mac selbst Kamera und Mikrofon hat. Fehlen sie, wird das iPhone zwar erkannt, aber nicht angezeigt. Den Grund nennt das Systemprotokoll:

```
skip headless device publishing in non magic, non wired state
```

headless-mic stellt beides bereit: einen stummen Audioeingang und eine virtuelle USB-Kamera ohne Bild. Daraufhin zeigt macOS das iPhone an. Den Ton überträgt weiterhin Apples eigene Continuity-Funktion.

## Fragen

**Welche Macs werden unterstützt?**<br>
Getestet auf einem Mac mini M4 mit macOS 27.2.1. Andere Macs ohne Kamera und Mikrofon können ebenfalls funktionieren. Rückmeldungen sind willkommen.

**Ist es sicher?**<br>
Es braucht kein Administrator-Passwort und installiert weder Treiber noch Kernel-Erweiterung. Es zeichnet nichts auf und sendet keine persönlichen Daten. Einmal am Tag fragt die App bei GitHub nach der neuesten Version. Das lässt sich in den Einstellungen abschalten. MacUSBIP ist in einer festen, signierten Version enthalten und läuft abgeschottet, ohne Internet und ohne Zugriff auf den Benutzerordner.

**Das iPhone erscheint nicht.**<br>
Beide Geräte brauchen denselben Apple Account, WLAN und Bluetooth müssen an sein, das iPhone muss gesperrt in der Nähe liegen, und der Mac darf weder AirPlay noch Sidecar verwenden. Siehe [Apples Voraussetzungen](https://support.apple.com/102546).

**Das iPhone ist verschwunden.**<br>
Das passiert, wenn am iPhone auf „Trennen“ getippt wurde. Kabel einmal anschließen, wieder abziehen und das iPhone sperren.

**Funktioniert es auch nach macOS-Updates?**<br>
Das lässt sich nicht garantieren. Ein Update kann das Verhalten ändern, auf dem headless-mic aufbaut.

**Die App meldet, dass der Dienst nicht startet.**<br>
Schalter einmal aus- und wieder einschalten. Einzelheiten zeigt dieser Befehl:

```sh
log show --last 10m --predicate 'subsystem == "io.github.michaelbehle.headless-mic"'
```

## Danke

Besonderer Dank gilt [**Tarek Wasfy**](https://github.com/tarekwasfy01) für [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP). Um ein virtuelles USB-Gerät mit macOS zu verbinden, ist eine Sonderfreigabe von Apple nötig. MacUSBIP stellt das als Open Source bereit. Ohne dieses Projekt wäre headless-mic nicht möglich. Wer headless-mic nützlich findet, darf gerne auch MacUSBIP einen Stern geben.

Mit Hilfe von Claude entwickelt. Download-Symbol von [Lucide](https://lucide.dev), siehe [THIRD-PARTY.md](THIRD-PARTY.md).

## Lizenz

Veröffentlicht unter der [MIT-Lizenz](LICENSE). MacUSBIP ist ein eigenes Projekt unter der BSD-2-Clause-Lizenz. Alle Lizenztexte stehen in der App unter **Hilfe → Lizenzen**.

<sub>headless-mic ist ein unabhängiges Projekt und wurde von Apple Inc. weder autorisiert noch gesponsert oder genehmigt. Mac, Mac mini, macOS und iPhone sind Marken von Apple Inc.</sub>
