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

## Finally, no more cable

I bought a Mac mini M4 two years ago. Since then I have wanted one simple thing: use my iPhone as a microphone, without a cable. It never worked. My Mac only showed the iPhone when I plugged it in. Every single time.

That annoyed me like crazy.

Now I know why it happens, and here is the fix. I still don't get why Apple does it.

Huge thanks to [**Tarek Wasfy**](https://github.com/tarekwasfy01), who built [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP). Without it, this would not work.

[Deutsch](README.de.md)

## Installation

First check that your iPhone works as a microphone **with** a cable. You also need macOS 14.2 or newer and Apple's command line tools (`xcode-select --install`).

Download the latest release, unzip it, open Terminal in that folder and run:

```sh
zsh install.sh
```

Unplug the iPhone, lock it and leave it near your Mac. That's it. It also starts by itself after every login.

Want to get rid of it? Run `zsh uninstall.sh`.

## How it works

Your Mac mini does find the iPhone. It just hides it, because the Mac has no camera and no microphone of its own. The system log says:

```
skip headless device publishing in non magic, non wired state
```

headless-mic pretends that both are there: a silent microphone and a USB camera without a picture. Then macOS shows the iPhone. The sound itself still goes through Apple's own feature.

## FAQ

**Which Macs does it work on?**<br>
I tested it on my Mac mini M4 with macOS 27.2.1. Other Macs without a camera and microphone may work too. Tell me if yours does.

**Is it safe?**<br>
It needs no admin password and installs no driver. It records nothing and sends nothing. You build it from this code on your own Mac. The installer downloads one fixed version of MacUSBIP, checks it and runs it locked down: no internet, no access to your files.

**My iPhone doesn't show up.**<br>
Same Apple Account on both, Wi-Fi and Bluetooth on, iPhone locked and nearby, no AirPlay or Sidecar running. See [Apple's list](https://support.apple.com/102546).

**It worked, now it's gone.**<br>
Someone probably tapped "Disconnect" on the iPhone. Plug the cable in once, unplug it, lock the iPhone.

**Will it work forever?**<br>
I don't know. A macOS update could break it.

**Can I ship this in my own app?**<br>
Not as it is. The camera uses a [USB test ID](https://pid.codes/1209/0001/) that must not be used in finished products.

## Credits

**Thank you, [Tarek Wasfy](https://github.com/tarekwasfy01)!** To connect a pretend USB camera, you need a special permission from Apple. [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) has it, and it is open source. That was the missing piece. If this helped you, please leave a star there too.

Built with help from Claude. The download symbol is from [Lucide](https://lucide.dev), see [THIRD-PARTY.md](THIRD-PARTY.md).

headless-mic is under the [MIT license](LICENSE). MacUSBIP is a separate project under the BSD 2-Clause license.

<sub>headless-mic is an independent project and has not been authorized, sponsored, or otherwise approved by Apple Inc. Mac, Mac mini, macOS and iPhone are trademarks of Apple Inc.</sub>
