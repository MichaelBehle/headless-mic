<div align="center">

<img src="assets/icon.svg" width="140" alt="headless-mic logo">

<h1>headless-mic</h1>

<p>Dein iPhone. Dein Mikrofon. Kein Kabel.</p>

<p>
<img src="https://img.shields.io/badge/macOS-Native-007EC6" alt="macOS: Native">
<img src="https://img.shields.io/badge/Source-Open-3FA32F" alt="Source: Open">
<img src="https://img.shields.io/badge/Price-Free-8957E5" alt="Price: Free">
</p>

<a href="https://github.com/MichaelBehle/headless-mic/releases/latest"><img src="assets/download-de.svg" height="54" alt="Neueste Version laden"></a>

<p><a href="#installation">Installation</a> · <a href="#so-funktioniert-es">So funktioniert es</a> · <a href="#fragen">Fragen</a> · <a href="#danke">Danke</a></p>

<img src="assets/banner.svg" width="100%" alt="Ein iPhone überträgt Ton ohne Kabel an einen Mac mini">

</div>

[English version](README.md)

## Über das Projekt

Am Mac mini steht ein iPhone normalerweise nur als Mikrofon bereit, solange es per Kabel verbunden ist. headless-mic hebt diese Einschränkung auf. Es läuft im Hintergrund und macht das iPhone kabellos verfügbar, als normales Eingabegerät von macOS in jeder App.

Ich bin an meinem eigenen Mac mini M4 auf dieses Problem gestoßen und habe mit Hilfe von [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) von [Tarek Wasfy](https://github.com/tarekwasfy01) eine Lösung gefunden. Der Quellcode ist offen und darf gerne genutzt, angepasst und weiterentwickelt werden.

## Installation

**Voraussetzungen**

- Ein Mac ohne eingebaute Kamera und Mikrofon mit macOS 14.2 oder neuer
- Apples Kommandozeilen-Werkzeuge: `xcode-select --install`
- Ein iPhone, das per Kabel bereits als Mikrofon funktioniert

**Einrichtung**

1. Neueste Version laden und entpacken.
2. Terminal im entpackten Ordner öffnen und ausführen:

   ```sh
   zsh install.sh
   ```

3. iPhone abstecken, sperren und in der Nähe des Macs liegen lassen.

Das iPhone erscheint danach unter **Systemeinstellungen → Ton → Eingabe**. Der Dienst startet bei jeder Anmeldung automatisch. Entfernen lässt er sich mit `zsh uninstall.sh`.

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
Es braucht kein Administrator-Passwort und installiert weder Treiber noch Kernel-Erweiterung. Es zeichnet nichts auf und sendet keine Daten. Es wird auf dem eigenen Mac aus dem Quellcode gebaut. MacUSBIP wird in einer festen Version geladen, anhand von Prüfsumme und Signatur geprüft und läuft abgeschottet, ohne Internet und ohne Zugriff auf den Benutzerordner.

**Das iPhone erscheint nicht.**<br>
Beide Geräte brauchen denselben Apple Account, WLAN und Bluetooth müssen an sein, das iPhone muss gesperrt in der Nähe liegen, und der Mac darf weder AirPlay noch Sidecar verwenden. Siehe [Apples Voraussetzungen](https://support.apple.com/102546).

**Das iPhone ist verschwunden.**<br>
Das passiert, wenn am iPhone auf „Trennen“ getippt wurde. Kabel einmal anschließen, wieder abziehen und das iPhone sperren.

**Funktioniert es auch nach macOS-Updates?**<br>
Das lässt sich nicht garantieren. Ein Update kann das Verhalten ändern, auf dem headless-mic aufbaut.

## Danke

Besonderer Dank gilt [**Tarek Wasfy**](https://github.com/tarekwasfy01) für [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP). Um ein virtuelles USB-Gerät mit macOS zu verbinden, ist eine Sonderfreigabe von Apple nötig. MacUSBIP stellt das als Open Source bereit. Ohne dieses Projekt wäre headless-mic nicht möglich. Wer headless-mic nützlich findet, darf gerne auch MacUSBIP einen Stern geben.

Mit Hilfe von Claude entwickelt. Download-Symbol von [Lucide](https://lucide.dev), siehe [THIRD-PARTY.md](THIRD-PARTY.md).

## Lizenz

Veröffentlicht unter der [MIT-Lizenz](LICENSE). MacUSBIP ist ein eigenes Projekt unter der BSD-2-Clause-Lizenz.

<sub>headless-mic ist ein unabhängiges Projekt und wurde von Apple Inc. weder autorisiert noch gesponsert oder genehmigt. Mac, Mac mini, macOS und iPhone sind Marken von Apple Inc.</sub>
