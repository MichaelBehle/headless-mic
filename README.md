<div align="center">

<img src="assets/icon.svg" width="140" alt="headless-mic logo">

<h1>headless-mic</h1>

<p>Your iPhone. Your microphone. No cables.</p>

<p>
<img src="https://img.shields.io/badge/macOS-Native-007EC6" alt="macOS: Native">
<img src="https://img.shields.io/badge/Source-Open-3FA32F" alt="Source: Open">
<img src="https://img.shields.io/badge/Price-Free-8957E5" alt="Price: Free">
</p>

<a href="https://github.com/MichaelBehle/headless-mic/releases/latest/download/Headless-Mic.dmg"><img src="assets/download.svg" height="54" alt="Download latest release"></a>

<p><a href="#installation">Installation</a> · <a href="#command-line">Command line</a> · <a href="#how-it-works">How it works</a> · <a href="#faq">FAQ</a> · <a href="#credits">Credits</a></p>

<img src="assets/banner.svg" width="100%" alt="An iPhone sends sound wirelessly to a Mac mini">

</div>

[Deutsche Version](README.de.md)

## About

On a Mac mini, an iPhone is normally available as a microphone only while it is connected with a cable. headless-mic removes that limitation. It runs in the background and makes the iPhone available wirelessly, as a regular macOS input device in every app.

I ran into this problem on my own Mac mini M4 and found a solution with the help of [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) by [Tarek Wasfy](https://github.com/tarekwasfy01). The source code is open. Feel free to use it, adapt it and contribute.

## Installation

You need a Mac without a built-in camera and microphone, running macOS 14.2 or later, and an iPhone that already works as a microphone over a cable.

**App**

1. [Download Headless Mic](https://github.com/MichaelBehle/headless-mic/releases/latest/download/Headless-Mic.dmg) and open the file.
2. Drag the app to **Applications** and open it there.
3. Turn on the switch.

<img src="assets/app.png" width="420" alt="Headless Mic with the switch turned on and the status Ready">

The app tells you when to unplug the iPhone and when it is ready. Close the window to keep the app in the menu bar only. The microphone stays on, even if you quit the app, and starts automatically at login.

**Homebrew**

```sh
brew tap michaelbehle/headless-mic https://github.com/MichaelBehle/headless-mic
brew install --cask michaelbehle/headless-mic/headless-mic
headless-mic on
```

**From source**

Requires Apple's command line tools (`xcode-select --install`).

```sh
git clone https://github.com/MichaelBehle/headless-mic.git
cd headless-mic
zsh build.sh --install
```

**Uninstall**

Turn off the switch and move the app to the Trash, or run `brew uninstall --cask headless-mic`.

## Command line

Homebrew adds the `headless-mic` command. Without Homebrew, it is located at `/Applications/Headless Mic.app/Contents/MacOS/headless-mic`.

| Command | Description |
|---|---|
| `headless-mic on` | Turn on, now and at every login |
| `headless-mic off` | Turn off |
| `headless-mic status` | Show the current state, with `--json` for scripts |
| `headless-mic devices` | List all audio devices |
| `headless-mic level` | Check the iPhone's input level |

## How it works

macOS offers a wireless iPhone only if the Mac has its own camera and microphone. On a Mac without them, the iPhone is detected but not listed. The system log shows the reason:

```
skip headless device publishing in non magic, non wired state
```

headless-mic provides both: a silent audio input and a virtual USB camera without a picture. macOS then lists the iPhone. Audio is still transmitted by Apple's own Continuity feature.

## FAQ

**Which Macs are supported?**<br>
Tested on a Mac mini M4 with macOS 27.2.1. Other Macs without a camera and microphone may work as well. Test reports are welcome.

**Is it safe?**<br>
It requires no administrator password and installs no driver or kernel extension. It does not record anything and sends no personal data. Once a day, the app asks GitHub for the latest version. You can turn this off in the settings. It includes a fixed, signed version of MacUSBIP and runs it in a sandbox without internet access or access to your home folder.

**The iPhone does not appear.**<br>
Make sure both devices use the same Apple Account, Wi-Fi and Bluetooth are on, the iPhone is locked and nearby, and the Mac is not using AirPlay or Sidecar. See [Apple's requirements](https://support.apple.com/102546).

**The iPhone has disappeared.**<br>
This happens after tapping "Disconnect" on the iPhone. Connect the cable once, unplug it and lock the iPhone.

**Will it keep working after macOS updates?**<br>
This cannot be guaranteed. An update may change the behavior headless-mic relies on.

**The app reports that the service does not start.**<br>
Turn the switch off and on again. For details, run:

```sh
log show --last 10m --predicate 'subsystem == "io.github.michaelbehle.headless-mic"'
```

## Credits

Special thanks to [**Tarek Wasfy**](https://github.com/tarekwasfy01) for [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP). Connecting a virtual USB device to macOS requires a special entitlement from Apple. MacUSBIP provides this as open source, and headless-mic would not be possible without it. If this project helps you, please consider starring MacUSBIP too.

Developed with the help of Claude. Download symbol from [Lucide](https://lucide.dev), see [THIRD-PARTY.md](THIRD-PARTY.md).

## License

Released under the [MIT license](LICENSE). MacUSBIP is a separate project under the BSD 2-Clause license. All license texts are included in the app under **Help → Licenses**.

<sub>headless-mic is an independent project and has not been authorized, sponsored, or otherwise approved by Apple Inc. Mac, Mac mini, macOS and iPhone are trademarks of Apple Inc.</sub>
