// The background service: one silent audio input, one virtual USB camera, and MacUSBIP to attach it.
import CoreAudio
import Foundation

func runEngine(client path: String) -> Never {
    // The sandbox compares real paths, so symbolic links are resolved first.
    let clientApp = URL(fileURLWithPath: path).resolvingSymlinksInPath().path
    let client = clientApp + "/Contents/MacOS/USBIPMac"
    guard FileManager.default.isExecutableFile(atPath: client), !clientApp.contains("\""), !clientApp.contains("\\") else {
        note("MacUSBIP not found at \(clientApp)"); exit(66)
    }

    guard VirtualCamera.start() else { exit(1) }
    UserDefaults.standard.set(appVersion, forKey: "serviceVersion")

    // Remove what a crashed run left behind: our own audio device and our own USB client.
    for d in devices() where text(d, kAudioDevicePropertyDeviceUID) == silentInputUID {
        note("Removed stale device: \(AudioHardwareDestroyAggregateDevice(d))")
    }
    let cleanup = Process()
    cleanup.executableURL = URL(fileURLWithPath: "/usr/bin/pkill")
    cleanup.arguments = ["-KILL", "-f", "USBIPMac --usbip-cli attach 127.0.0.1:\(VirtualCamera.port) \(VirtualCamera.busID)"]
    try? cleanup.run(); cleanup.waitUntilExit()

    let tap = CATapDescription(stereoMixdownOfProcesses: [])
    tap.name = "headless-mic"
    tap.isPrivate = false
    tap.muteBehavior = .unmuted
    var tapID = AudioObjectID(kAudioObjectUnknown)
    var err = AudioHardwareCreateProcessTap(tap, &tapID)
    note("Tap: \(err) id=\(tapID)")
    guard err == noErr else { exit(1) }
    let desc: [String: Any] = [
        kAudioAggregateDeviceNameKey: "headless-mic (silent)",
        kAudioAggregateDeviceUIDKey: silentInputUID,
        kAudioAggregateDeviceIsPrivateKey: false,
        kAudioAggregateDeviceTapListKey: [[kAudioSubTapUIDKey: tap.uuid.uuidString]],
    ]
    var agg = AudioObjectID(kAudioObjectUnknown)
    err = AudioHardwareCreateAggregateDevice(desc as CFDictionary, &agg)
    note("Device: \(err) id=\(agg)")
    guard err == noErr else { AudioHardwareDestroyProcessTap(tapID); exit(1) }
    // Attaches our camera through MacUSBIP, confined by the profile below, and restarts it if it stops.
    let profile = """
    (version 1)
    (allow default)
    ; Network: only our own camera on this Mac
    (deny network*)
    (allow network-outbound (remote tcp "localhost:\(VirtualCamera.port)"))
    ; No personal files, no writing, no other programs
    (deny file-read* (subpath "/Users") (subpath "/Volumes"))
    (allow file-read-metadata)
    (allow file-read* (subpath "\(clientApp)"))
    (deny file-write*)
    (allow file-write* (literal "/dev/null") (literal "/dev/dtracehelper"))
    (deny process-exec*)
    (allow process-exec (literal "\(client)"))
    """
    var child: Process?
    var childStart = Date.distantPast
    var stopping = false

    func startClient() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/sandbox-exec")
        p.arguments = ["-p", profile, client, "--usbip-cli", "attach", "127.0.0.1:\(VirtualCamera.port)", VirtualCamera.busID]
        p.currentDirectoryURL = URL(fileURLWithPath: "/")
        p.standardInput = FileHandle.nullDevice; p.standardOutput = FileHandle.nullDevice; p.standardError = FileHandle.nullDevice
        childStart = Date()
        do { try p.run(); child = p; note("Attaching camera") }
        catch { child = nil; note("Attaching failed: \(error.localizedDescription)") }
    }

    // If only our silent device is the default input, the iPhone takes over. Any other choice is left alone.
    func preferPhone() {
        guard number(sys, kAudioHardwarePropertyDefaultInputDevice) == agg, var phone = devices().first(where: isPhone) else { return }
        var a = addr(kAudioHardwarePropertyDefaultInputDevice)
        let e = AudioObjectSetPropertyData(sys, &a, 0, nil, 4, &phone)
        note("iPhone is now the default input: \(e)")
    }
    for s in [kAudioHardwarePropertyDevices, kAudioHardwarePropertyDefaultInputDevice] {
        var a = addr(s)
        AudioObjectAddPropertyListenerBlock(sys, &a, .main) { _, _ in preferPhone() }
    }

    let watch = DispatchSource.makeTimerSource(queue: .main)
    watch.schedule(deadline: .now(), repeating: 5)
    watch.setEventHandler {
        guard !stopping else { return }
        let age = Date().timeIntervalSince(childStart)
        if let c = child, c.isRunning {
            if age > 40, !VirtualCamera.connected {
                note("Camera has no connection, restarting")
                kill(c.processIdentifier, SIGKILL); child = nil
            }
        } else if age > 10 { startClient() }
    }
    watch.resume()

    var sources: [DispatchSourceSignal] = []
    for s in [SIGTERM, SIGINT] {
        signal(s, SIG_IGN)
        let q = DispatchSource.makeSignalSource(signal: s, queue: .main)
        q.setEventHandler {
            stopping = true
            if let c = child, c.isRunning { c.interrupt(); usleep(1_500_000); if c.isRunning { kill(c.processIdentifier, SIGKILL) } }
            AudioHardwareDestroyAggregateDevice(agg); AudioHardwareDestroyProcessTap(tapID); exit(0)
        }
        q.resume(); sources.append(q)
    }
    dispatchMain()
}
