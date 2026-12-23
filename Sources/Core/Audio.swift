// Small helpers around Core Audio, shared by the app and the command line tool.
import CoreAudio
import Foundation

let silentInputUID = "io.github.michaelbehle.headless-mic.input"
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

func isPhone(_ d: AudioObjectID) -> Bool {
    let t = number(d, kAudioDevicePropertyTransportType)
    return inputStreams(d) > 0 && (t == kAudioDeviceTransportTypeContinuityCaptureWired || t == kAudioDeviceTransportTypeContinuityCaptureWireless)
}
