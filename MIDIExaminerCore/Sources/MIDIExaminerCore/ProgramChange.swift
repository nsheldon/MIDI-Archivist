/// A sound selection on one channel.
public struct ProgramChange: Sendable, Equatable {
    public enum Origin: Sendable, Equatable {
        case event
        /// A bank select in mid-song with no program change after it.
        case bankChange
        /// The channel plays notes without a program change, so it uses program 0.
        case assumed
    }

    public var track: Int
    public var port: Int
    /// 1-16.
    public var channel: Int
    /// 0-127.
    public var program: Int
    public var bank: Bank
    public var isDrums: Bool
    public var tick: Int
    public var origin: Origin = .event
    /// Nil if the standard is unknown or has no sound there.
    public var name: PatchName?
}

/// A part of the file's setup that is tracked separately: one channel of one port.
struct Part: Hashable, Comparable {
    var port: Int
    var channel: Int

    static func < (a: Part, b: Part) -> Bool { (a.port, a.channel) < (b.port, b.channel) }
}

extension ProgramChange {
    var part: Part { Part(port: port, channel: channel) }
}

/// The events that decide which sounds a file uses, from all tracks in playing order.
struct SoundSetup {
    struct BankChange {
        var tick: Int
        /// Position among all events, to order events on the same tick.
        var order: Int
        var bank: Bank
    }

    struct BankSelect: Hashable {
        var channel: Int
        var isMSB: Bool
        var value: Int
    }

    var standards: Set<MIDIStandard> = []
    var bankSelects: Set<BankSelect> = []
    var programs: [ProgramChange] = []

    private var programOrders: [Int] = []
    private var bankChanges: [Part: [BankChange]] = [:]
    private var noteTicks: [Part: [Int]] = [:]
    private var drumSettings: [Part: [(tick: Int, isDrums: Bool)]] = [:]

    init(_ file: MIDIFile) {
        struct TimedEvent {
            var tick: Int
            var track: Int
            var port: Int
            var kind: MIDIEvent.Kind
        }
        var events: [TimedEvent] = []
        for (track, content) in file.tracks.enumerated() {
            var tick = 0, port = 0
            for event in content.events {
                tick += event.delta
                switch event.kind {
                case .meta(.port(let number)): port = number
                case .sysEx, .channel(_, .noteOn), .channel(_, .controlChange(0, _)),
                     .channel(_, .controlChange(32, _)), .channel(_, .programChange):
                    events.append(TimedEvent(tick: tick, track: track, port: port, kind: event.kind))
                default: break
                }
            }
        }
        // The offset keeps events on the same tick in file order.
        let sorted = events.enumerated().sorted { ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset) }

        var banks: [Part: Bank] = [:]
        for (order, event) in sorted.map(\.element).enumerated() {
            switch event.kind {
            case .sysEx(let data):
                if let standard = SysExMessage(data).standard { standards.insert(standard) }
                if let (channel, isDrums) = SysExMessage.drumPart(data) {
                    drumSettings[Part(port: event.port, channel: channel), default: []].append((event.tick, isDrums))
                }
            case .channel(let channel, let message):
                let part = Part(port: event.port, channel: channel + 1)
                switch message {
                case .noteOn(_, let velocity) where velocity > 0:
                    noteTicks[part, default: []].append(event.tick)
                case .controlChange(let controller, let value):
                    let isMSB = controller == 0
                    bankSelects.insert(BankSelect(channel: part.channel, isMSB: isMSB, value: value))
                    if isMSB { banks[part, default: Bank()].msb = value } else { banks[part, default: Bank()].lsb = value }
                    bankChanges[part, default: []].append(BankChange(tick: event.tick, order: order, bank: banks[part]!))
                case .programChange(let program):
                    programs.append(ProgramChange(track: event.track, port: part.port, channel: part.channel,
                                                  program: program, bank: banks[part, default: Bank()],
                                                  isDrums: part.channel == 10, tick: event.tick))
                    programOrders.append(order)
                default: break
                }
            default: break
            }
        }
        pairLateBankSelects()
        addMidSongBankChanges()
    }

    /// Some files send the program change before its bank select. Pair the two when no
    /// note and no other program change comes between them.
    private mutating func pairLateBankSelects() {
        for index in programs.indices where programs[index].bank == Bank() {
            let program = programs[index], part = program.part
            let firstNote = noteTicks[part]?.first ?? .max
            let late = (bankChanges[part] ?? []).filter {
                $0.order > programOrders[index] && $0.tick <= firstNote
            }
            guard let first = late.first(where: { $0.bank != Bank() }),
                  // Both halves of a bank select usually share a tick, so use the last one.
                  let change = late.last(where: { $0.tick == first.tick }),
                  !hasNote(on: part, after: program.tick, before: change.tick),
                  !programs.indices.contains(where: {
                      programs[$0].part == part && programOrders[$0] > programOrders[index]
                          && programs[$0].tick <= firstNote
                  })
            else { continue }
            programs[index].bank = change.bank
        }
    }

    private func hasNote(on part: Part, after start: Int, before end: Int) -> Bool {
        noteTicks[part, default: []].contains { start < $0 && $0 < end }
    }

    /// Lists a bank select in mid-song that no program change follows, so that it is visible.
    private mutating func addMidSongBankChanges() {
        for part in bankChanges.keys.sorted() {
            let firstNote = noteTicks[part]?.first ?? .max
            let own = programs.filter { $0.part == part }
            guard let last = own.last else { continue }
            let changes = bankChanges[part]!
            for (index, change) in changes.enumerated()
            where change.tick > firstNote && change.tick >= last.tick && change.bank != Bank() {
                if index + 1 < changes.count, changes[index + 1].tick == change.tick { continue }
                guard !programs.contains(where: {
                    $0.part == part && $0.program == last.program && $0.bank == change.bank
                }) else { continue }
                var program = last
                program.bank = change.bank
                program.tick = change.tick
                program.origin = .bankChange
                programs.append(program)
            }
        }
    }

    /// Adds program 0 for channels that play notes without choosing a sound.
    mutating func addAssumedPrograms() {
        let parts = Set(programs.map(\.part))
        for (part, ticks) in noteTicks.sorted(by: { $0.key < $1.key }) where !parts.contains(part) {
            programs.append(ProgramChange(track: 0, port: part.port, channel: part.channel, program: 0, bank: Bank(),
                                          isDrums: part.channel == 10, tick: ticks[0], origin: .assumed))
        }
    }

    /// Whether the part plays drums when this sound is selected.
    func isDrums(_ program: ProgramChange, standard: MIDIStandard) -> Bool {
        switch standard {
        case .gm: return program.channel == 10
        case .gm2: return program.bank.msb == 120 || (program.channel == 10 && program.bank.msb != 121)
        case .xg where [126, 127].contains(program.bank.msb): return true
        case .xg where [48, 64].contains(program.bank.msb): return false
        case .gs, .xg:
            // A setting that arrives after the program change still counts before the first note.
            let firstNote = noteTicks[program.part]?.first ?? .max
            let deadline = program.tick <= firstNote ? firstNote : program.tick
            let setting = drumSettings[program.part]?.last { $0.tick <= deadline }
            return setting?.isDrums ?? (program.channel == 10)
        }
    }
}
