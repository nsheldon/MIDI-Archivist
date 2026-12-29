import Foundation

public enum MIDIStandard: String, Sendable, CaseIterable {
    case gm = "GM", gm2 = "GM2", gs = "GS", xg = "XG"
}

/// A Bank Select pair: controller 0 (MSB) and controller 32 (LSB).
public struct Bank: Sendable, Hashable {
    public var msb: Int
    public var lsb: Int

    public init(msb: Int = 0, lsb: Int = 0) {
        self.msb = msb
        self.lsb = lsb
    }
}

public struct PatchName: Sendable, Equatable {
    public let text: String
    /// True when the requested bank has no such sound, so `text` names the basic
    /// sound that a module would play instead.
    public let isSubstitute: Bool
}

/// Sound Canvas generations. The raw value is the Bank Select LSB of its sound map.
public enum SoundCanvas: Int, Sendable, Comparable, CaseIterable {
    case sc55 = 1, sc88, sc88Pro, sc8850

    public static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }

    public var name: String {
        switch self {
        case .sc55: "SC-55"
        case .sc88: "SC-88"
        case .sc88Pro: "SC-88Pro"
        case .sc8850: "SC-8850"
        }
    }
}

/// Yamaha XG modules, in the order they added voices.
public enum XGModule: String, Sendable, Comparable, CaseIterable {
    case mu50 = "MU50", mu80 = "MU80", mu90 = "MU90", mu100 = "MU100", mu128 = "MU128", mu1000 = "MU1000"

    private var order: Int { Self.allCases.firstIndex(of: self)! }
    public static func < (a: Self, b: Self) -> Bool { a.order < b.order }

    /// The XG level that Yamaha assigns to the module.
    public var level: Int {
        switch self {
        case .mu50, .mu80, .mu90: 1
        case .mu100: 2
        case .mu128, .mu1000: 3
        }
    }
}

/// Patch and drum kit names for GM, GM2, GS and XG. Programs count from 0.
public struct PatchCatalog: Sendable {
    public static let shared = PatchCatalog()

    struct Key: Hashable {
        var standard: MIDIStandard
        var isDrumKit: Bool
        var bank: Bank
        var program: Int
    }

    struct Entry {
        var name: String
        var introduced: XGModule?
    }

    let entries: [Key: Entry]

    private init() {
        guard let url = Bundle.module.url(forResource: "PatchNames", withExtension: "tsv"),
              let text = try? String(contentsOf: url, encoding: .utf8)
        else { fatalError("PatchNames.tsv is missing from the app") }
        var entries: [Key: Entry] = [:]
        for line in text.split(separator: "\n") where !line.hasPrefix("#") {
            let fields = line.split(separator: "\t")
            guard fields.count == 7, let standard = MIDIStandard(rawValue: String(fields[0])),
                  let msb = Int(fields[2]), let lsb = Int(fields[3]), let program = Int(fields[4])
            else { fatalError("Bad line in PatchNames.tsv: \(line)") }
            let key = Key(standard: standard, isDrumKit: fields[1] == "kit",
                          bank: Bank(msb: msb, lsb: lsb), program: program)
            entries[key] = Entry(name: String(fields[5]), introduced: XGModule(rawValue: String(fields[6])))
        }
        self.entries = entries
    }

    /// The name of a patch or drum kit, or nil if the standard has no sound there.
    public func name(for program: Int, bank: Bank, isDrumKit: Bool, standard: MIDIStandard) -> PatchName? {
        func exact(_ msb: Int, _ lsb: Int) -> PatchName? {
            entry(standard, isDrumKit, msb, lsb, program).map { PatchName(text: $0.name, isSubstitute: false) }
        }
        func substitute(_ msb: Int, _ lsb: Int, program: Int) -> PatchName? {
            entry(standard, isDrumKit, msb, lsb, program).map { PatchName(text: $0.name, isSubstitute: true) }
        }

        switch standard {
        case .gm:
            // GM has no banks, and one drum kit.
            return exact(0, 0) ?? substitute(0, 0, program: 0)
        case .gm2:
            let msb = isDrumKit ? 120 : 121
            return exact(msb, isDrumKit ? 0 : bank.lsb) ?? substitute(msb, 0, program: isDrumKit ? 0 : program)
        case .gs:
            return gsName(program, bank: bank, isDrumKit: isDrumKit)
        case .xg:
            // XG drum kits ignore the LSB. Without a bank select, the drum channel is on bank 127.
            if isDrumKit { return exact(bank.msb == 126 ? 126 : 127, 0) }
            // Gaps in the melodic banks are filled with the basic voice. Other banks stay silent.
            return exact(bank.msb, bank.lsb) ?? (bank.msb == 0 ? substitute(0, 0, program: program) : nil)
        }
    }

    private func gsName(_ program: Int, bank: Bank, isDrumKit: Bool) -> PatchName? {
        if isDrumKit, program == 64 || program == 65 {
            return PatchName(text: "User Drum Set \(program + 1)", isSubstitute: false)
        }
        if !isDrumKit, bank.msb == 64 || bank.msb == 65 {
            return PatchName(text: "User Instrument", isSubstitute: false)
        }
        // Kits ignore the MSB, and the CM-64 banks are the same in every map.
        let variation = isDrumKit ? 0 : bank.msb
        let isCM64 = variation >= 126
        let asksForMap = !isCM64 && 1...4 ~= bank.lsb
        // A variation that doesn't exist falls back to the basic sound, but the CM-64 banks stay silent.
        for msb in variation == 0 || isCM64 ? [variation] : [variation, 0] {
            for map in isCM64 ? [1] : Self.gsMapOrder(lsb: bank.lsb) {
                if let entry = entry(.gs, isDrumKit, msb, map, program) {
                    let isExact = msb == variation && (!asksForMap || map == bank.lsb)
                    return PatchName(text: entry.name, isSubstitute: !isExact)
                }
            }
        }
        return nil
    }

    /// Without a map in the LSB, the module's front panel decides, so use the oldest map with the sound.
    private static func gsMapOrder(lsb: Int) -> [Int] {
        1...4 ~= lsb ? Array((1...lsb).reversed()) : [1, 2, 3, 4]
    }

    /// The first Sound Canvas with this patch or kit.
    func soundCanvas(for program: Int, msb: Int, isDrumKit: Bool) -> (SoundCanvas, name: String)? {
        for map in SoundCanvas.allCases {
            if let entry = entry(.gs, isDrumKit, isDrumKit ? 0 : msb, map.rawValue, program) { return (map, entry.name) }
        }
        return nil
    }

    /// The first XG module with this exact voice or kit.
    func xgModule(for program: Int, bank: Bank, isDrumKit: Bool) -> (XGModule, name: String)? {
        let msb = isDrumKit ? (bank.msb == 126 ? 126 : 127) : bank.msb
        guard let entry = entry(.xg, isDrumKit, msb, isDrumKit ? 0 : bank.lsb, program),
              let module = entry.introduced else { return nil }
        return (module, entry.name)
    }

    private func entry(_ standard: MIDIStandard, _ isDrumKit: Bool, _ msb: Int, _ lsb: Int, _ program: Int) -> Entry? {
        entries[Key(standard: standard, isDrumKit: isDrumKit, bank: Bank(msb: msb, lsb: lsb), program: program)]
    }
}
