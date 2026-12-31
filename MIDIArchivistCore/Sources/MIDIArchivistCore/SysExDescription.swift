import Foundation


/// Who a SysEx message is for and what it does, in words. The data excludes F0 and F7.
public struct SysExDescription: Sendable, Equatable {
    /// The standard, maker or model, such as "GS" or "Roland JV-1080 family".
    public let category: String
    /// Empty if the message isn't recognized.
    public let meaning: String

    public init(_ data: [UInt8]) {
        (category, meaning) = Self.describe(data)
    }

    private static let catalog = SysExCatalog.shared

    private static func describe(_ data: [UInt8]) -> (String, String) {
        guard let maker = data.first else { return ("Empty", "") }
        switch maker {
        case 0x7E, 0x7F: return ("Universal", universal(data))
        case 0x7D: return ("Private Use", iMUSE(data))
        // The device ID and maker are sometimes swapped. Oberheim, which is 10, doesn't use these numbers.
        case 0x10 where data.count > 3 && [0x41, 0x43].contains(data[1]):
            return ("Damaged", "Looks like a \(data[1] == 0x41 ? "Roland" : "Yamaha") message with its first two bytes swapped")
        default: break
        }
        guard let model = catalog.name(.model, data) else { return (unknownModel(data), "") }
        switch model {
        case "Roland GS": return ("GS", roland(data, modelLength: 1, describe: gs))
        case "Yamaha XG": return ("XG", yamaha(data, describe: xg))
        case "Yamaha MU series": return (model, yamaha(data) { _, _ in nil })
        case "Roland Sound Canvas": return (model, roland(data, modelLength: 1, describe: soundCanvas))
        case "Roland MT-32 family": return (model, roland(data, modelLength: 1, describe: mt32))
        case _ where maker == 0x41:
            return (model, roland(data, modelLength: rolandModel(data).count) { _, _ in nil })
        default: return (model, "")
        }
    }

    // MARK: Makers and models

    private static func unknownModel(_ data: [UInt8]) -> String {
        // An ID that starts with 00 has three bytes.
        let id = data.prefix(data[0] == 0 ? 3 : 1)
        guard let maker = catalog.name(.maker, data) else { return "Unknown maker \(hex(id))" }
        let model = data[0] == 0x41 ? rolandModel(data) : []
        return model.isEmpty ? maker : "\(maker) model \(hex(model))"
    }

    /// Roland's model IDs have one or more 00 bytes in newer products. Empty if the
    /// message doesn't have the usual layout: maker, device, model, command.
    private static func rolandModel(_ data: [UInt8]) -> ArraySlice<UInt8> {
        guard let end = data.indices.dropFirst(2).first(where: { data[$0] != 0 }), end + 1 < data.count,
              [0x11, 0x12].contains(data[end + 1]) else { return [] }
        return data[2...end]
    }

    // MARK: Universal

    private static func universal(_ data: [UInt8]) -> String {
        guard let name = catalog.name(.universal, data) else { return "" }
        if data.count >= 6, data.starts(with: [0x7F]), data[2] == 4, data[3] == 1 {
            let volume = Int(data[4] & 0x7F) | Int(data[5] & 0x7F) << 7
            return "\(name) = \((volume * 100 + 8191) / 16383)%"
        }
        return name
    }

    // MARK: Private use

    /// LucasArts games such as TIE Fighter use the private ID to control their iMUSE music
    /// system. Others can use the same ID, so this is only a likely meaning.
    private static func iMUSE(_ data: [UInt8]) -> String {
        guard data.count >= 3, let meaning = iMUSECommands[data[1]] else { return "" }
        return "Probably LucasArts iMUSE: \(meaning)"
    }

    private static let iMUSECommands: [UInt8: String] = [
        0: "part setup", 1: "part control", 2: "start of song", 16: "AdLib instrument for a part",
        17: "AdLib global instrument", 33: "parameter adjustment", 48: "jump point", 49: "transpose point",
        50: "part on/off point", 51: "volume change point", 52: "program change point",
        53: "part transpose point", 64: "marker", 80: "loop start", 81: "loop end", 96: "instrument choice",
    ]

    // MARK: Roland

    /// Layout: 41, device, model, command, address, data, checksum.
    private static func roland(_ data: [UInt8], modelLength: Int,
                               describe: (ArraySlice<UInt8>, ArraySlice<UInt8>) -> String?) -> String {
        let command = 2 + modelLength
        guard modelLength > 0, data.count > command else { return "" }
        let address = data[(command + 1)...].prefix(3)
        switch data[command] {
        case 0x11:
            return "Data request" + (address.count == 3 ? describe(address, []).map { ": \($0)" } ?? "" : "")
        case 0x12:
            guard data.count >= command + 6 else { return "Data" }
            return describe(address, data[(command + 4)...].dropLast()) ?? "Data"
        default: return ""
        }
    }

    private static func gs(_ address: ArraySlice<UInt8>, _ values: ArraySlice<UInt8>) -> String? {
        var address = Array(address), place = ""
        // Port B has its own copy of these settings.
        if address[0] == 0x50 || address[0] == 0x51 {
            address[0] -= 0x10
            place = "Port B "
        }
        guard let name = catalog.name(.gs, address) else { return nil }
        let block = Int(address[1] & 0x0F)
        switch (address[0], address[1] >> 4) {
        case (0x40, 1...4): place += "Part \(gsPart(block: block)) "
        case (0x41, let map) where block > 0:
            place += "Drum Map \(map + 1) \(MIDINames.note(Int(address[2] & 0x7F))) "
        default: break
        }
        if name == "GS Reset", values.first ?? 0 == 0 { return place + name }
        if ["Patch Name", "Drum Map Name"].contains(name) { return place + name + quoted(values) }
        if name == "Voice Reserve", values.count == 16 {
            // The message has part 10 first. Show the parts in order.
            let voices = values.enumerated().sorted { gsPart(block: $0.offset) < gsPart(block: $1.offset) }
            return "\(place)\(name) by Part = \(voices.map { "\($0.element)" }.joined(separator: " "))"
        }
        if name == "EFX Type", values.count == 2, let effect = catalog.name(.insertionEffectGS, values) {
            return "\(place)\(name) = \(effect)"
        }
        if name == "Scale Tuning", values.count == 12 { return place + scaleTuning(values) }
        let labels: [String]? = switch name {
        case "Reverb Macro": ["Room 1", "Room 2", "Room 3", "Hall 1", "Hall 2", "Plate", "Delay", "Panning Delay"]
        case "Chorus Macro":
            ["Chorus 1", "Chorus 2", "Chorus 3", "Chorus 4", "Feedback Chorus", "Flanger", "Short Delay",
             "Short Delay with Feedback"]
        case "Delay Macro":
            ["Delay 1", "Delay 2", "Delay 3", "Delay 4", "Pan Delay 1", "Pan Delay 2", "Pan Delay 3", "Pan Delay 4",
             "Delay to Reverb", "Pan Repeat"]
        case "Use for Rhythm Part": ["Off", "Drum Map 1", "Drum Map 2"]
        case "Receive Channel": (1...16).map(String.init) + ["Off"]
        case "System Mode Set": ["Mode 1", "Mode 2"]
        case "EQ On/Off", "EFX Assign": ["Off", "On"]
        default: nil
        }
        // A macro can be followed by its separate settings. Show only the main ones, to keep it short.
        let details: [(index: Int, title: String)] = switch name {
        case "Reverb Macro": [(3, "Level"), (4, "Time")]
        case "Chorus Macro": [(2, "Level"), (6, "Depth")]
        default: []
        }
        guard !details.isEmpty else { return place + setting(name, values, labels: labels) }
        let all = Array(values)
        return place + setting(name, values.prefix(1), labels: labels)
            + details.filter { $0.index < all.count }.map { ", \($0.title) \(all[$0.index])" }.joined()
    }

    /// Offsets in cents for the 12 notes from C to B. Lists only the notes that are changed.
    private static func scaleTuning(_ values: ArraySlice<UInt8>) -> String {
        let notes = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let changes = zip(notes, values).filter { $1 != 64 }.map { "\($0) \(ParameterChange.signed(Int($1) - 64))" }
        return changes.isEmpty ? "Scale Tuning = Equal Temperament"
            : "Scale Tuning (cents) = \(changes.joined(separator: ", "))"
    }

    /// Block 0 is part 10, blocks 1-9 are parts 1-9, and the rest are parts 11-16.
    static func gsPart(block: Int) -> Int { block == 0 ? 10 : block < 10 ? block : block + 1 }

    private static func soundCanvas(_ address: ArraySlice<UInt8>, _ values: ArraySlice<UInt8>) -> String? {
        let address = Array(address)
        return switch (address[0], address[1]) {
        case (0x10, 0): "Display Text" + quoted(values)
        case (0x10, 0x20) where address[2] == 0: "Display Page = \(values.first.map { $0 == 0 ? "Level Bars" : "\($0)" } ?? "")"
        case (0x10, 0x20): "Display Time" + (values.first.map { " = \((Double($0) * 0.48).formatted()) seconds" } ?? "")
        case (0x10, 1...5): "Display Bitmap"
        default: nil
        }
    }

    private static func mt32(_ address: ArraySlice<UInt8>, _ values: ArraySlice<UInt8>) -> String? {
        switch address.first {
        case 0x20: "Display Text" + quoted(values)
        case 0x7F: "Reset"
        default: nil
        }
    }

    // MARK: Yamaha

    /// Layout: 43, action and device, model, address, data. A bulk dump has its size
    /// before the address and a checksum at the end.
    private static func yamaha(_ data: [UInt8], describe: (ArraySlice<UInt8>, ArraySlice<UInt8>) -> String?) -> String {
        func details(_ start: Int, _ values: ArraySlice<UInt8>) -> String? {
            data.count >= start + 3 ? describe(data[start..<start + 3], values) : nil
        }
        func action(_ title: String, _ start: Int) -> String { title + (details(start, []).map { ": \($0)" } ?? "") }
        switch data[1] >> 4 {
        case 0: return action("Bulk dump", 5)
        case 1: return details(3, data.dropFirst(6)) ?? "Data"
        case 2: return action("Dump request", 3)
        case 3: return action("Data request", 3)
        default: return ""
        }
    }

    private static func xg(_ address: ArraySlice<UInt8>, _ values: ArraySlice<UInt8>) -> String? {
        guard let name = catalog.name(.xg, address) else { return nil }
        let address = Array(address)
        let place = switch address[0] {
        case 0x03: "Insertion \(Int(address[1]) + 1) "
        case 0x08, 0x0A: "Part \(Int(address[1]) + 1) "
        case 0x10: "A/D Part \(Int(address[1]) + 1) "
        case 0x30...0x3F: "Drum Setup \(address[0] - 0x2F) \(MIDINames.note(Int(address[1] & 0x7F))) "
        default: ""
        }
        switch name {
        case "XG System On", "All Parameter Reset", "Display Bitmap": return name
        case "Display Text": return name + quoted(values)
        case "Receive Channel" where values.first == 0x7F: return place + name + " = Off"
        case "Receive Channel":
            // 16 channels on each of ports A-D.
            let channels = ["A", "B", "C", "D"].flatMap { port in (1...16).map { "\(port)\($0)" } }
            return place + setting(name, values, labels: channels)
        case "Part Mode":
            return place + setting(name, values, labels: ["Normal", "Drums"] + (1...4).map { "Drum Setup \($0)" })
        default: return place + setting(name.replacing("Insertion Effect", with: "Effect"), values)
        }
    }

    // MARK: Values

    private static func setting(_ name: String, _ values: ArraySlice<UInt8>, labels: [String]? = nil) -> String {
        guard let first = values.first.map(Int.init) else { return name }
        if name == "Master Tune", values.count == 4, values.allSatisfy({ $0 < 16 }) {
            // One hex digit per byte, in steps of 0.1 cent from 400.
            let tuning = values.reduce(0) { $0 << 4 | Int($1) }
            return "\(name) = \(ParameterChange.cents(Double(tuning - 0x400) / 10))"
        }
        if values.count > 4 { return "\(name) (\(values.count) bytes)" }
        if values.count > 1 { return "\(name) = \(values.map(String.init).joined(separator: ", "))" }
        if let labels, labels.indices.contains(first) { return "\(name) = \(labels[first])" }
        if name.hasPrefix("Receive "), first < 2 { return "\(name) = \(first == 0 ? "Off" : "On")" }
        if ["Master Key Shift", "Pitch Key Shift", "Transpose", "Note Shift"].contains(name) {
            return "\(name) = \(ParameterChange.signed(first - 64)) semitones"
        }
        if name.hasPrefix("Scale Tuning ") { return "\(name) = \(ParameterChange.signed(first - 64)) cents" }
        return "\(name) = \(first)"
    }

    private static func quoted(_ values: ArraySlice<UInt8>) -> String {
        let text = String(decoding: values.map { (0x20...0x7E).contains($0) ? $0 : 0x20 }, as: UTF8.self)
            .trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? "" : " \u{201C}\(text)\u{201D}"
    }

    private static func hex(_ bytes: ArraySlice<UInt8>) -> String {
        bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16, uppercase: true) }.joined(separator: " ")
    }
}
