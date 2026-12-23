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

## Endlich ohne Kabel

Ich habe mir vor zwei Jahren einen Mac mini M4 gekauft. Seitdem wollte ich nur eins: mein iPhone ohne Kabel als Mikrofon benutzen. Ging nie. Der Mac hat das iPhone nur angezeigt, wenn ich es eingesteckt habe. Jedes einzelne Mal.

Das hat mich extrem genervt.

Jetzt weiß ich, woran es liegt, und hier ist die Lösung. Warum Apple das so macht, verstehe ich immer noch nicht.

Vielen Dank an [**Tarek Wasfy**](https://github.com/tarekwasfy01) für [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP). Ohne das würde es nicht gehen.

[English](README.md)

## Installation

Prüfe zuerst, ob dein iPhone **mit** Kabel als Mikrofon funktioniert. Du brauchst außerdem macOS 14.2 oder neuer und Apples Kommandozeilen-Werkzeuge (`xcode-select --install`).

Neueste Version laden, entpacken, Terminal in diesem Ordner öffnen und eingeben:

```sh
zsh install.sh
```

iPhone abstecken, sperren und in der Nähe vom Mac liegen lassen. Fertig. Nach jeder Anmeldung startet es von selbst.

Wieder loswerden: `zsh uninstall.sh`.

## So funktioniert es

Dein Mac mini findet das iPhone. Er versteckt es nur, weil er selbst keine Kamera und kein Mikrofon hat. Im Systemprotokoll steht:

```
skip headless device publishing in non magic, non wired state
```

headless-mic tut so, als wäre beides da: ein stummes Mikrofon und eine USB-Kamera ohne Bild. Dann zeigt macOS das iPhone an. Der Ton läuft weiter über Apples eigene Funktion.

## Fragen

**Auf welchen Macs geht das?**<br>
Getestet habe ich es auf meinem Mac mini M4 mit macOS 27.2.1. Andere Macs ohne Kamera und Mikrofon könnten auch gehen. Sag Bescheid, wenn es bei dir klappt.

**Ist das sicher?**<br>
Es braucht kein Admin-Passwort und installiert keinen Treiber. Es nimmt nichts auf und verschickt nichts. Du baust es aus diesem Code auf deinem eigenen Mac. MacUSBIP wird in einer festen Version geladen, geprüft und eingesperrt: kein Internet, kein Zugriff auf deine Dateien.

**Mein iPhone taucht nicht auf.**<br>
Gleicher Apple Account, WLAN und Bluetooth an, iPhone gesperrt und in der Nähe, kein AirPlay oder Sidecar. Siehe [Apples Liste](https://support.apple.com/102546).

**Es ging, jetzt ist es weg.**<br>
Wahrscheinlich hat jemand am iPhone auf „Trennen“ getippt. Einmal Kabel rein, wieder raus, iPhone sperren.

**Geht das für immer?**<br>
Weiß ich nicht. Ein macOS-Update kann es kaputt machen.

## Danke

**Danke, [Tarek Wasfy](https://github.com/tarekwasfy01)!** Um eine vorgetäuschte USB-Kamera anzuschließen, braucht man eine Sonderfreigabe von Apple. [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) hat sie und ist Open Source. Genau das hat gefehlt. Wenn es dir geholfen hat, lass dort bitte auch einen Stern da.

Mit Hilfe von Claude gebaut. Das Download-Symbol ist von [Lucide](https://lucide.dev), siehe [THIRD-PARTY.md](THIRD-PARTY.md).

headless-mic steht unter der [MIT-Lizenz](LICENSE). MacUSBIP ist ein eigenes Projekt unter der BSD-2-Clause-Lizenz.

<sub>headless-mic ist ein unabhängiges Projekt und wurde von Apple Inc. weder autorisiert noch gesponsert oder genehmigt. Mac, Mac mini, macOS und iPhone sind Marken von Apple Inc.</sub>
