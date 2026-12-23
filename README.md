<div align="center">

<img src="assets/icon.svg" width="140" alt="headless-mic logo">

<h1>headless-mic</h1>

<p>Your iPhone. Your microphone. No cables.</p>

<p>
<img src="https://img.shields.io/badge/macOS-Native-007EC6" alt="macOS: Native">
<img src="https://img.shields.io/badge/Source-Open-3FA32F" alt="Source: Open">
<img src="https://img.shields.io/badge/Price-Free-8957E5" alt="Price: Free">
</p>

<a href="https://github.com/MichaelBehle/headless-mic/releases/latest"><img src="assets/download.svg" height="54" alt="Download latest release"></a>

<p><a href="#installation">Installation</a> · <a href="#how-it-works">How it works</a> · <a href="#faq">FAQ</a> · <a href="#credits">Credits</a></p>

<img src="assets/banner.svg" width="100%" alt="An iPhone sends sound wirelessly to a Mac mini">

</div>

[Deutsche Version](README.de.md)

## About

On a Mac mini, an iPhone is normally available as a microphone only while it is connected with a cable. headless-mic removes that limitation. It runs in the background and makes the iPhone available wirelessly, as a regular macOS input device in every app.

I ran into this problem on my own Mac mini M4 and found a solution with the help of [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) by [Tarek Wasfy](https://github.com/tarekwasfy01). The source code is open. Feel free to use it, adapt it and contribute.

## Installation

**Requirements**

- A Mac without a built-in camera and microphone, running macOS 14.2 or later
- Apple's command line tools: `xcode-select --install`
- An iPhone that already works as a microphone over a cable

**Setup**

1. Download the latest release and unzip it.
2. Open Terminal in the unzipped folder and run:

   ```sh
   zsh install.sh
   ```

3. Unplug the iPhone, lock it and keep it near the Mac.

The iPhone then appears under **System Settings → Sound → Input**. The service starts automatically at login. To remove it, run `zsh uninstall.sh`.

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
It requires no administrator password and installs no driver or kernel extension. It does not record or send any data. It is compiled from source on your Mac. The installer downloads a fixed MacUSBIP version, verifies its checksum and signature, and runs it in a sandbox without internet access or access to your home folder.

**The iPhone does not appear.**<br>
Make sure both devices use the same Apple Account, Wi-Fi and Bluetooth are on, the iPhone is locked and nearby, and the Mac is not using AirPlay or Sidecar. See [Apple's requirements](https://support.apple.com/102546).

**The iPhone has disappeared.**<br>
This happens after tapping "Disconnect" on the iPhone. Connect the cable once, unplug it and lock the iPhone.

**Will it keep working after macOS updates?**<br>
This cannot be guaranteed. An update may change the behavior headless-mic relies on.

**Can I redistribute it as a prebuilt app?**<br>
Not in its current form. The virtual camera uses a [USB test ID](https://pid.codes/1209/0001/) that is not intended for distributed products.

## Credits

Special thanks to [**Tarek Wasfy**](https://github.com/tarekwasfy01) for [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP). Connecting a virtual USB device to macOS requires a special entitlement from Apple. MacUSBIP provides this as open source, and headless-mic would not be possible without it. If this project helps you, please consider starring MacUSBIP too.

Developed with the help of Claude. Download symbol from [Lucide](https://lucide.dev), see [THIRD-PARTY.md](THIRD-PARTY.md).

## License

Released under the [MIT license](LICENSE). MacUSBIP is a separate project under the BSD 2-Clause license.

<sub>headless-mic is an independent project and has not been authorized, sponsored, or otherwise approved by Apple Inc. Mac, Mac mini, macOS and iPhone are trademarks of Apple Inc.</sub>
