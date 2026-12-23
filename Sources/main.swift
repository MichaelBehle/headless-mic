// headless-mic: makes macOS offer an iPhone as a wireless microphone on Macs without a built-in camera and mic.
// While it runs, it provides one silent audio input and one virtual USB camera.
import CoreAudio
import Foundation

let uid = "io.github.michaelbehle.headless-mic.input"
let sys = AudioObjectID(kAudioObjectSystemObject)

func addr(_ s: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: s, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}
func text(_ id: AudioObjectID, _ s: AudioObjectPropertySelector) -> String {
    var a = addr(s), n = UInt32(MemoryLayout<CFString?>.size); var v: Unmanaged<CFString>?
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &n, &v) == noErr, let v else { return "?" }
    return v.takeRetainedValue() as String
}
func number(_ id: AudioObjectID, _ s: AudioObjectPropertySelector) -> UInt32 {
    var a = addr(s), n = UInt32(4), v: UInt32 = 0
    return AudioObjectGetPropertyData(id, &a, 0, nil, &n, &v) == noErr ? v : 0
}
func inputStreams(_ id: AudioObjectID) -> Int {
    var a = addr(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput), n: UInt32 = 0
    return AudioObjectGetPropertyDataSize(id, &a, 0, nil, &n) == noErr ? Int(n) / 4 : 0
}
func devices() -> [AudioObjectID] {
    var a = addr(kAudioHardwarePropertyDevices), n: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(sys, &a, 0, nil, &n) == noErr else { return [] }
    var l = [AudioObjectID](repeating: 0, count: Int(n) / 4)
    return AudioObjectGetPropertyData(sys, &a, 0, nil, &n, &l) == noErr ? l : []
}
func fourCC(_ v: UInt32) -> String { String(bytes: [24, 16, 8, 0].map { UInt8((v >> $0) & 255) }, encoding: .ascii) ?? "\(v)" }
func list() {
    let def = number(sys, kAudioHardwarePropertyDefaultInputDevice)
    for d in devices() {
        print("\(d) in=\(inputStreams(d)) \(fourCC(number(d, kAudioDevicePropertyTransportType)))\(d == def ? " DEFAULT-INPUT" : "") | \(text(d, kAudioObjectPropertyName)) | \(text(d, kAudioDevicePropertyDeviceUID))")
    }
}

func isPhone(_ d: AudioObjectID) -> Bool {
    let t = number(d, kAudioDevicePropertyTransportType)
    return inputStreams(d) > 0 && (t == kAudioDeviceTransportTypeContinuityCaptureWired || t == kAudioDeviceTransportTypeContinuityCaptureWireless)
}

setvbuf(stdout, nil, _IOLBF, 0)
let arguments = CommandLine.arguments
if arguments.contains("--list") { list(); exit(0) }
if arguments.contains("--has-phone") { exit(devices().contains(where: isPhone) ? 0 : 1) }
if arguments.contains("--level") {
    // Listens to the iPhone microphone for eight seconds and prints only the peak level. No audio is stored.
    guard let d = devices().first(where: isPhone) else { print("Level: no iPhone microphone available"); exit(2) }
    let kind = fourCC(number(d, kAudioDevicePropertyTransportType))
    var peak: Float = 0, frames = 0, proc: AudioDeviceIOProcID?
    let q = DispatchQueue(label: "level")
    let e = AudioDeviceCreateIOProcIDWithBlock(&proc, d, q) { _, input, _, _, _ in
        for b in UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input)) {
            guard let p = b.mData?.assumingMemoryBound(to: Float.self) else { continue }
            let n = Int(b.mDataByteSize) / 4; frames += n
            for i in 0..<n { peak = max(peak, abs(p[i])) }
        }
    }
    let st = AudioDeviceStart(d, proc)
    Thread.sleep(forTimeInterval: 8)
    AudioDeviceStop(d, proc)
    q.sync { print("Level: \(kind) create=\(e) start=\(st) frames=\(frames) peak=\(peak)") }
    exit(frames > 0 ? 0 : 3)
}
guard let flag = arguments.firstIndex(of: "--client"), flag + 1 < arguments.count else {
    print("Usage: headless-mic --client \"/path/to/USBIP Client.app\" | --list | --level | --has-phone"); exit(64)
}
// The sandbox compares real paths, so symbolic links are resolved first.
let clientApp = URL(fileURLWithPath: arguments[flag + 1]).resolvingSymlinksInPath().path
let client = clientApp + "/Contents/MacOS/USBIPMac"
guard FileManager.default.isExecutableFile(atPath: client), !clientApp.contains("\""), !clientApp.contains("\\") else {
    print("MacUSBIP not found at \(clientApp)"); exit(66)
}

guard VirtualCamera.start() else { exit(1) }

// Remove what a crashed run left behind: our own audio device and our own USB client.
for d in devices() where text(d, kAudioDevicePropertyDeviceUID) == uid {
    print("Removed stale device: \(AudioHardwareDestroyAggregateDevice(d))")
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
print("Tap: \(err) id=\(tapID)")
guard err == noErr else { exit(1) }
let desc: [String: Any] = [
    kAudioAggregateDeviceNameKey: "headless-mic (silent)",
    kAudioAggregateDeviceUIDKey: uid,
    kAudioAggregateDeviceIsPrivateKey: false,
    kAudioAggregateDeviceTapListKey: [[kAudioSubTapUIDKey: tap.uuid.uuidString]],
]
var agg = AudioObjectID(kAudioObjectUnknown)
err = AudioHardwareCreateAggregateDevice(desc as CFDictionary, &agg)
print("Device: \(err) id=\(agg)")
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
    do { try p.run(); child = p; print("\(Date()) Attaching camera") }
    catch { child = nil; print("\(Date()) Attaching failed: \(error.localizedDescription)") }
}

// If only our silent device is the default input, the iPhone takes over. Any other choice is left alone.
func preferPhone() {
    guard number(sys, kAudioHardwarePropertyDefaultInputDevice) == agg, var phone = devices().first(where: isPhone) else { return }
    var a = addr(kAudioHardwarePropertyDefaultInputDevice)
    let e = AudioObjectSetPropertyData(sys, &a, 0, nil, 4, &phone)
    print("\(Date()) iPhone is now the default input: \(e)")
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
            print("\(Date()) Camera has no connection, restarting")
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
