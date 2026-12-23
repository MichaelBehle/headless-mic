<img src="assets/icon.svg" width="96" alt="">

# headless-mic

**Use your iPhone as a wireless microphone on a Mac mini. No cable, no extra hardware, no iPhone app.**

[Deutsche Version](README.de.md)

## Two years later, it finally works

I have had this problem ever since I bought my Mac mini M4, about two years ago. Like anyone else, I simply wanted to use my iPhone as a wireless microphone. My Mac mini only ever showed it when I plugged in a cable. Plugging the phone in every single time is annoying for so many reasons, and I never understood what the point was.

Now I have found the reason. I still don't understand the point.

## The reason

The Mac mini finds the iPhone wirelessly. It just doesn't show it.

macOS checks whether the Mac has **a camera and a microphone of its own**. A Mac mini has neither, so macOS treats it as a "headless" device and hides the wireless iPhone. With a cable, that check does not apply. The system log even says so:

```
skip headless device publishing in non magic, non wired state
```

headless-mic gives macOS what it is looking for: a silent audio input and a virtual USB camera without a picture. From then on macOS offers the iPhone by itself. The sound still travels through Apple's own Continuity feature, not through this tool.

```mermaid
flowchart LR
    A[iPhone nearby] --> B{Does the Mac have<br>a camera and a mic?}
    B -- "No: plain Mac mini" --> C[iPhone stays hidden<br>until you plug in a cable]
    B -- "Yes: with headless-mic" --> D[iPhone appears<br>as a wireless microphone]
```

## A big thank you to Tarek Wasfy

This fix would not exist without [**Tarek Wasfy**](https://github.com/tarekwasfy01) and [**MacUSBIP**](https://github.com/tarekwasfy01/MacUSBIP).

Plugging a virtual USB camera into macOS requires a special permission from Apple. MacUSBIP has it, and Tarek shares the work with everyone, as open source. That was the missing piece after two years of plugging in a cable. Thank you, Tarek!

If headless-mic helps you, please give [MacUSBIP](https://github.com/tarekwasfy01/MacUSBIP) a star too.

## Install

You need:

- a Mac without a built-in camera and microphone, with macOS 14.2 or newer
- Apple's command line tools (`xcode-select --install`)
- an iPhone that already works as a microphone **with** a cable

```sh
git clone https://github.com/MichaelBehle/headless-mic.git
cd headless-mic
./install.sh
```

Then lock the iPhone and leave it near the Mac. It appears in **System Settings → Sound → Input** and in your apps. The service starts at every login.

To remove everything:

```sh
./uninstall.sh
```

### Tested on

| Mac | macOS | Result |
|---|---|---|
| Mac mini M4 | 27.2.1 | works wirelessly |

This is a young project, tested on one Mac so far. Reports from other Macs and macOS versions are very welcome.

## Is it safe?

- No administrator password, no driver, no kernel extension, no changes to macOS files.
- headless-mic is built from this source code on your own Mac.
- It records nothing and sends nothing. The virtual camera has no picture and only listens on `127.0.0.1`.
- The installer downloads one fixed version of MacUSBIP from its official release page and checks its checksum and signature. MacUSBIP's own installer, admin helper and audio driver are **not** used.
- MacUSBIP runs in a sandbox: no internet, no access to your home folder or other drives, no writing.

## Troubleshooting

**The iPhone does not appear.** Check [Apple's requirements](https://support.apple.com/102546): same Apple Account with two-factor authentication, Wi-Fi and Bluetooth on, Continuity Camera enabled on the iPhone. The Mac must not be using AirPlay or Sidecar.

**It worked and then disappeared.** Did someone tap **Disconnect** on the iPhone? macOS then hides it. Connect the cable once, unplug it and lock the iPhone.

**See what is going on:**

```sh
"$HOME/Library/Application Support/headless-mic/headless-mic" --list
tail ~/Library/Logs/headless-mic.log
```

In the list, `ccwl` is an iPhone that is connected wirelessly.

## Good to know

- A macOS update can break this at any time.
- The virtual camera uses the shared [pid.codes test ID](https://pid.codes/1209/0001/) `1209:0001`. It is not unique and is meant for testing only. Please do not ship it in prebuilt binaries. A dedicated ID is planned.
- `sandbox-exec`, used to confine MacUSBIP, is marked as deprecated by Apple but still works.

## License

[MIT](LICENSE). MacUSBIP is a separate project by Tarek Wasfy under the BSD 2-Clause license. It is downloaded from its own release page and is not part of this repository. The microphone symbol comes from [Lucide](https://lucide.dev), see [THIRD-PARTY.md](THIRD-PARTY.md).

headless-mic is an independent project and has not been authorized, sponsored, or otherwise approved by Apple Inc. Mac, Mac mini, macOS and iPhone are trademarks of Apple Inc.
