// headless-mic: makes macOS offer an iPhone as a wireless microphone on Macs without a built-in camera and mic.
// This is the command line tool. The same binary runs in the background as "headless-mic run".
import CoreAudio
import Foundation
import os

// Homebrew links this tool into its bin folder. The service belongs to the app bundle, so continue from the real path.
if let path = Bundle.main.executablePath, case let real = URL(fileURLWithPath: path).resolvingSymlinksInPath().path, real != path {
    var argv = CommandLine.arguments.map { strdup($0) } + [nil]
    execv(real, &argv)
}

private let logger = Logger(subsystem: "io.github.michaelbehle.headless-mic", category: "service")
func note(_ message: String) { print("\(Date()) \(message)"); logger.notice("\(message, privacy: .public)") }
func fail(_ message: String, _ code: Int32 = 1) -> Never { FileHandle.standardError.write(Data("headless-mic: \(message)\n".utf8)); exit(code) }

let help = """
Use your iPhone as a wireless microphone on a Mac without a built-in one.

Usage: headless-mic <command>

  on           Turn on, now and at every login
  off          Turn off
  status       Show the current state (--json for scripts)
  devices      List all audio devices
  level        Listen to the iPhone for 8 seconds and print the peak level
  run          Run in the foreground, without a login service
  version      Print the version
"""

func describe(_ s: Status) -> String {
    switch s.state {
    case .off: "Off. Turn it on with: headless-mic on"
    case .needsApproval: "Waiting for approval in System Settings > General > Login Items & Extensions"
    case .starting: "Starting"
    case .unplug: "On. Unplug the iPhone, lock it and keep it near the Mac."
    case .searching: "On. Waiting for the iPhone. Lock it and keep it near the Mac."
    case .ready: "Ready. Your iPhone is available as a wireless microphone."
    }
}

func level() -> Never {
    // Prints only the peak level. No audio is stored.
    guard let d = devices().first(where: isPhone) else { fail("no iPhone microphone available", 2) }
    var peak: Float = 0, frames = 0, proc: AudioDeviceIOProcID?
    let q = DispatchQueue(label: "level")
    let created = AudioDeviceCreateIOProcIDWithBlock(&proc, d, q) { _, input, _, _, _ in
        for b in UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input)) {
            guard let p = b.mData?.assumingMemoryBound(to: Float.self) else { continue }
            let n = Int(b.mDataByteSize) / 4; frames += n
            for i in 0..<n { peak = max(peak, abs(p[i])) }
        }
    }
    let started = AudioDeviceStart(d, proc)
    Thread.sleep(forTimeInterval: 8)
    AudioDeviceStop(d, proc)
    q.sync { print("create=\(created) start=\(started) frames=\(frames) peak=\(peak)") }
    exit(frames > 0 ? 0 : 3)
}

setvbuf(stdout, nil, _IOLBF, 0)
let arguments = Array(CommandLine.arguments.dropFirst())
switch arguments.first ?? "help" {
case "on":
    guard !Switch.mustBeMoved else { fail("move Headless Mic to the Applications folder first") }
    do { try Switch.on() } catch { if agent.status != .requiresApproval { fail(error.localizedDescription) } }
    for _ in 0..<60 where [.starting, .off].contains(Status.current().state) { Thread.sleep(forTimeInterval: 0.5) }
    let s = Status.current(); print(describe(s)); exit(s.running ? 0 : 1)
case "off":
    do { try Switch.off() } catch { fail(error.localizedDescription) }
    for _ in 0..<20 where Status.current().running { Thread.sleep(forTimeInterval: 0.5) }
    print(describe(Status.current()))
case "status":
    let s = Status.current()
    if arguments.contains("--json") {
        let o: [String: Any] = ["state": s.state.rawValue, "running": s.running, "cable": s.cable, "iphone": s.phone ?? NSNull()]
        print(String(decoding: try! JSONSerialization.data(withJSONObject: o, options: [.sortedKeys]), as: UTF8.self))
    } else { print(describe(s)) }
    exit(s.state == .ready ? 0 : 1)
case "devices":
    let standard = number(sys, kAudioHardwarePropertyDefaultInputDevice)
    for d in devices() { print("\(d == standard ? "*" : " ") \(inputStreams(d) > 0 ? "in " : "out") \(fourCC(number(d, kAudioDevicePropertyTransportType)))  \(text(d, kAudioObjectPropertyName))") }
case "level": level()
case "run":
    let given = arguments.firstIndex(of: "--client").flatMap { $0 + 1 < arguments.count ? arguments[$0 + 1] : nil }
    runEngine(client: given ?? Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/USBIP Client.app").path)
case "version", "--version": print("headless-mic \(appVersion)")
case "help", "--help", "-h": print(help)
default: FileHandle.standardError.write(Data((help + "\n").utf8)); exit(64)
}
