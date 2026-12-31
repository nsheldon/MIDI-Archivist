import Foundation
import MIDIArchivistCore
import Observation

/// The connected MIDI devices, and the ones that the user chose for playing.
@MainActor @Observable
final class MIDIDevices {
    /// A device that the user chose. It may not be connected now.
    struct Choice: Hashable {
        var id: Int32
        var name: String
    }

    private(set) var connected = MIDIDestination.all
    /// There is no default, because a MIDI port can lead to something that isn't a synth.
    var main: Choice? = load("MIDIOutput") {
        didSet {
            save(main, "MIDIOutput")
            onChoice?()
        }
    }
    /// For the second port of files that use two. Nil means the main output.
    var second: Choice? = load("SecondMIDIOutput") {
        didSet {
            save(second, "SecondMIDIOutput")
            onChoice?()
        }
    }

    /// Called when the user chooses another device.
    @ObservationIgnored var onChoice: (() -> Void)?

    func refresh() { connected = MIDIDestination.all }

    /// The connected device for a choice. A device can get a new ID, for example on another USB port.
    func device(for choice: Choice?) -> MIDIDestination? {
        guard let choice else { return nil }
        return connected.first { $0.id == choice.id } ?? connected.first { $0.name == choice.name }
    }

    private static func load(_ key: String) -> Choice? {
        let defaults = UserDefaults.standard
        guard let name = defaults.string(forKey: key + "Name") else { return nil }
        return Choice(id: Int32(truncatingIfNeeded: defaults.integer(forKey: key + "ID")), name: name)
    }

    private func save(_ choice: Choice?, _ key: String) {
        UserDefaults.standard.set(choice.map { Int($0.id) }, forKey: key + "ID")
        UserDefaults.standard.set(choice?.name, forKey: key + "Name")
    }
}
