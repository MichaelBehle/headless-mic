<img src="assets/icon.svg" width="96" alt="">

# headless-mic

**Das iPhone als kabelloses Mikrofon am Mac mini. Ohne Kabel, ohne Zusatzgerät, ohne iPhone-App.**

[English version](README.md)

## Nach zwei Jahren geht es endlich

Seit ich vor rund zwei Jahren meinen Mac mini M4 gekauft habe, habe ich dieses Problem. Ich wollte mein iPhone einfach kabellos als Mikrofon nutzen, so selbstverständlich wie jeder andere auch. Mein Mac mini hat es aber nur angezeigt, wenn ich ein Kabel eingesteckt habe. Das iPhone jedes Mal einzustecken, nervt aus so vielen Gründen, und ich habe nie kapiert, was das soll.

Jetzt habe ich den Grund gefunden. Was das soll, weiß ich immer noch nicht.

## Der Grund

Der Mac mini findet das iPhone auch ohne Kabel. Er zeigt es nur nicht an.

macOS prüft, ob der Mac **selbst eine Kamera und ein Mikrofon** hat. Der Mac mini hat beides nicht. Deshalb behandelt macOS ihn als „headless“ und blendet das kabellose iPhone aus. Mit Kabel gilt diese Prüfung nicht. Das steht sogar im Systemprotokoll:

```
skip headless device publishing in non magic, non wired state
```

headless-mic gibt macOS, wonach es sucht: einen stummen Audioeingang und eine virtuelle USB-Kamera ohne Bild. Danach bietet macOS das iPhone von selbst an. Der Ton läuft weiterhin über Apples eigene Funktion und nicht über dieses Programm.

## Ein großes Dankeschön an Tarek Wasfy

Ohne [**Tarek Wasfy**](https://github.com/tarekwasfy01) und [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP) gäbe es diese Lösung nicht.

Um eine virtuelle USB-Kamera an macOS anzuschließen, braucht man eine Sonderfreigabe von Apple. MacUSBIP hat sie, und Tarek teilt die Arbeit als Open Source mit allen. Genau dieses Teil hat nach zwei Jahren Kabelstecken gefehlt. Danke, Tarek!

Wenn dir headless-mic hilft, gib bitte auch [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) einen Stern.

## Installieren

Du brauchst:

- einen Mac ohne eingebaute Kamera und Mikrofon, mit macOS 14.2 oder neuer
- Apples Kommandozeilen-Werkzeuge (`xcode-select --install`)
- ein iPhone, das **mit** Kabel schon als Mikrofon funktioniert

```sh
git clone https://github.com/MichaelBehle/headless-mic.git
cd headless-mic
./install.sh
```

Danach das iPhone sperren und in der Nähe des Macs liegen lassen. Es erscheint unter **Systemeinstellungen → Ton → Eingabe** und in deinen Apps. Der Dienst startet bei jeder Anmeldung. Mit `./uninstall.sh` ist alles wieder weg.

Getestet ist es bisher nur auf einem Mac mini M4 mit macOS 27.2.1. Rückmeldungen zu anderen Macs sind sehr willkommen.

Sicherheit, Fehlersuche und Grenzen stehen in der [englischen Anleitung](README.md#is-it-safe).

## Lizenz

[MIT](LICENSE). MacUSBIP ist ein eigenes Projekt von Tarek Wasfy unter der BSD-2-Clause-Lizenz und nicht Teil dieses Repos.

headless-mic ist ein unabhängiges Projekt und wurde von Apple Inc. weder autorisiert noch gesponsert oder genehmigt. Mac, Mac mini, macOS und iPhone sind Marken von Apple Inc.
