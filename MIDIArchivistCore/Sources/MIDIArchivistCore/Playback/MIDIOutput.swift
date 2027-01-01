import CoreMIDI
import Dispatch

/// A device, or a port of a device, that can receive MIDI.
public struct MIDIDestination: Sendable, Hashable, Identifiable {
    /// Stays the same when the device is connected again.
    public let id: Int32
    public let name: String

    /// All destinations that are connected now.
    public static var all: [MIDIDestination] {
        (0..<MIDIGetNumberOfDestinations()).compactMap { index in
            let endpoint = MIDIGetDestination(index)
            var id: Int32 = 0, name: Unmanaged<CFString>?
            guard endpoint != 0, MIDIObjectGetIntegerProperty(endpoint, kMIDIPropertyUniqueID, &id) == noErr,
                  MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &name) == noErr,
                  let name = name?.takeRetainedValue() as String? else { return nil }
            return MIDIDestination(id: id, name: name)
        }
    }

    fileprivate static func endpoint(_ id: Int32) -> MIDIEndpointRef? {
        var object: MIDIObjectRef = 0, type = MIDIObjectType.other
        guard MIDIObjectFindByUniqueID(id, &object, &type) == noErr,
              type == .destination || type == .externalDestination else { return nil }
        return object
    }
}

/// Sends messages to devices through Core MIDI.
///
/// `destinations` and `isFailing` are used only on the playback engine's queue.
public final class MIDIOutput: PlaybackOutput, @unchecked Sendable {
    private var client: MIDIClientRef = 0
    private var port: MIDIPortRef = 0
    private var destinations: [MIDIEndpointRef?] = [nil, nil]
    private var isFailing = false
    private let onFailure: @Sendable (Bool) -> Void

    /// `onDevicesChange` is called on any thread when a device is connected or removed.
    /// `onFailure` is called with true when messages stop reaching the main output, and with false when they might again.
    public init(onDevicesChange: @escaping @Sendable () -> Void, onFailure: @escaping @Sendable (Bool) -> Void = { _ in }) {
        self.onFailure = onFailure
        MIDIClientCreateWithBlock("MIDI Archivist" as CFString, &client) { notification in
            if notification.pointee.messageID == .msgSetupChanged { onDevicesChange() }
        }
        MIDIOutputPortCreate(client, "Player" as CFString, &port)
    }

    deinit { MIDIClientDispose(client) }

    /// Call this only from `PlaybackEngine.changeOutput`. Nil sends nothing.
    public func connect(main: Int32?, second: Int32?) {
        destinations = [main, second].map { $0.flatMap(MIDIDestination.endpoint) }
        report(failing: false)
    }

    private func report(failing: Bool) {
        guard failing != isFailing else { return }
        isFailing = failing
        onFailure(failing)
    }

    /// Seconds on the clock that Core MIDI uses.
    public static var now: Double { Double(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)) / 1e9 }
    public var now: Double { Self.now }

    public func send(_ bytes: [UInt8], to output: Int, at time: Double) {
        guard let destination = destinations[output] else {
            if output == 0 { report(failing: true) }
            return
        }
        let timestamp = Self.hostTime(time)
        // A packet's length has to fit in 16 bits, but SysEx can go on in the next one.
        for start in stride(from: 0, to: bytes.count, by: 32_768) {
            let chunk = Array(bytes[start..<min(start + 32_768, bytes.count)])
            let size = MemoryLayout<MIDIPacketList>.size + chunk.count
            withUnsafeTemporaryAllocation(byteCount: size, alignment: MemoryLayout<MIDIPacketList>.alignment) { buffer in
                let list = buffer.baseAddress!.assumingMemoryBound(to: MIDIPacketList.self)
                let packet = MIDIPacketListInit(list)
                MIDIPacketListAdd(list, size, packet, timestamp, chunk.count, chunk)
                let status = MIDISend(port, destination, list)
                if output == 0 { report(failing: status != noErr) }
            }
        }
    }

    private static let timebase: mach_timebase_info_data_t = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return info
    }()

    private static func hostTime(_ seconds: Double) -> MIDITimeStamp {
        MIDITimeStamp(seconds * 1e9 * Double(timebase.denom) / Double(timebase.numer))
    }
}
