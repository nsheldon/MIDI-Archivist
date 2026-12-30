/// Which MIDI standard a file is written for, the sounds it selects, and what it needs to play.
public struct SoundAnalysis: Sendable, Equatable {
    /// How the standard was decided.
    public enum Basis: Sendable, Equatable {
        case sysEx
        /// The file asks for GM but uses GM2 drum kits.
        case upgradedFromGM(reason: String)
        /// There was no reset SysEx, so the standard was worked out from other events.
        case assumed(reason: String)
        case unknown(reason: String)

        public var isAssumed: Bool {
            if case .assumed = self { true } else { false }
        }
    }

    /// The oldest module that has every sound in the file.
    public struct Requirement: Sendable, Equatable {
        public enum Module: Sendable, Equatable {
            case soundCanvas(SoundCanvas), xg(XGModule)
        }

        public let module: Module
        /// The sounds that rule out older modules, in alphabetical order.
        public let sounds: [String]

        public var device: String {
            switch module {
            case .soundCanvas(let module): module.name
            case .xg(let module): "\(module.rawValue) (XG Level \(module.level))"
            }
        }
    }

    public struct BankValues: Sendable, Equatable {
        public let channel: Int
        public let msbs: [Int]
        public let lsbs: [Int]
    }

    public let standard: MIDIStandard?
    public let basis: Basis
    public let programs: [ProgramChange]
    public let requirement: Requirement?
    /// The Bank Select values that each channel receives.
    public let bankValues: [BankValues]
    /// CM-64 sound banks that a GS file uses: "PCM" or "LA".
    public let cm64Banks: [String]

    public init(_ file: MIDIFile) {
        var setup = SoundSetup(file)
        (standard, basis) = StandardDetector(setup: setup).detect()
        bankValues = Dictionary(grouping: setup.bankSelects, by: \.channel).sorted { $0.key < $1.key }.map { channel, selects in
            BankValues(channel: channel, msbs: selects.filter(\.isMSB).map(\.value).sorted(),
                       lsbs: selects.filter { !$0.isMSB }.map(\.value).sorted())
        }

        guard let standard else {
            programs = setup.programs
            requirement = nil
            cm64Banks = []
            return
        }
        setup.addAssumedPrograms()
        let programs = setup.programs.map { program in
            var program = program
            program.isDrums = setup.isDrums(program, standard: standard)
            program.name = PatchCatalog.shared.name(for: program.program, bank: program.bank,
                                                    isDrumKit: program.isDrums, standard: standard)
            return program
        }
        self.programs = programs
        let msbs = Set(programs.filter { !$0.isDrums }.map(\.bank.msb))
        cm64Banks = standard == .gs ? [(126, "PCM"), (127, "LA")].filter { msbs.contains($0.0) }.map(\.1) : []
        requirement = switch standard {
        case .gm, .gm2: nil
        case .gs: Self.requiredSoundCanvas(programs)
        case .xg: Self.requiredXGModule(programs)
        }
    }

    private static func requiredSoundCanvas(_ programs: [ProgramChange]) -> Requirement {
        let sounds = programs.filter { $0.isDrums || $0.bank.msb < 126 }.compactMap {
            PatchCatalog.shared.soundCanvas(for: $0.program, msb: $0.bank.msb, isDrumKit: $0.isDrums)
        }
        let needed = sounds.map(\.0).max() ?? .sc55
        return Requirement(module: .soundCanvas(needed),
                           sounds: needed == .sc55 ? [] : Set(sounds.filter { $0.0 == needed }.map(\.name)).sorted())
    }

    private static func requiredXGModule(_ programs: [ProgramChange]) -> Requirement {
        let sounds = programs.compactMap {
            PatchCatalog.shared.xgModule(for: $0.program, bank: $0.bank, isDrumKit: $0.isDrums)
        }
        let needed = sounds.map(\.0).max() ?? .mu50
        return Requirement(module: .xg(needed),
                           sounds: needed == .mu50 ? [] : Set(sounds.filter { $0.0 == needed }.map(\.name)).sorted())
    }
}
