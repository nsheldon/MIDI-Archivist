/// The settings that a channel has at some point in a song, so that playing can start there.
struct ChannelState {
    private struct Parameter: Equatable {
        var isRegistered: Bool
        var msb: Int
        var lsb: Int
    }

    private var controllers: [Int: Int] = [:]
    private var bank: [Int: Int] = [:]
    /// The program, with the bank that was chosen for it.
    private var program: (number: Int, bank: [Int: Int])?
    private var selection: Parameter?
    private var selectionBytes: [Int: Int] = [:]
    /// In the order they were first set.
    private var parameters: [(parameter: Parameter, data: [Int: Int])] = []
    private var bend: Int?
    private var aftertouch: Int?

    /// Settings that a synth has until a song changes them, but that Reset All Controllers leaves alone.
    static let defaults = [7: 100, 10: 64, 91: 40, 93: 0]

    mutating func apply(_ message: ChannelMessage) {
        switch message {
        case .noteOn, .noteOff, .polyAftertouch: break
        case .programChange(let number): program = (number, bank)
        case .channelAftertouch(let value): aftertouch = value
        case .pitchBend(let value): bend = value
        case .controlChange(let controller, let value):
            switch controller {
            case 0, 32: bank[controller] = value
            case 6, 38: setParameter(controller, value)
            case 98...101:
                selectionBytes[controller] = value
                let isRegistered = controller >= 100
                if let msb = selectionBytes[isRegistered ? 101 : 99], let lsb = selectionBytes[isRegistered ? 100 : 98],
                   (msb, lsb) != (127, 127) {
                    selection = Parameter(isRegistered: isRegistered, msb: msb, lsb: lsb)
                } else {
                    selection = nil
                }
            // Steps can't be repeated without knowing the starting value. The others aren't settings.
            case 96, 97, 120, 122, 123: break
            case 121:
                for reset in [1, 2, 11] + Array(64...69) { controllers[reset] = nil }
                (bend, aftertouch, selection, selectionBytes) = (nil, nil, nil, [:])
            default: controllers[controller] = value
            }
        }
    }

    private mutating func setParameter(_ controller: Int, _ value: Int) {
        guard let selection else { return }
        if let index = parameters.firstIndex(where: { $0.parameter == selection }) {
            parameters[index].data[controller] = value
        } else {
            parameters.append((selection, [controller: value]))
        }
    }

    /// `changed` has the controllers that were sent earlier. Those without a setting here get their defaults.
    func messages(changed: Set<Int>) -> [ChannelMessage] {
        var messages: [ChannelMessage] = []
        func add(_ controller: Int, _ value: Int) { messages.append(.controlChange(controller: controller, value: value)) }
        func add(_ values: [Int: Int]) { values.sorted { $0.key < $1.key }.forEach { add($0.key, $0.value) } }
        func select(_ parameter: Parameter) {
            add(parameter.isRegistered ? 101 : 99, parameter.msb)
            add(parameter.isRegistered ? 100 : 98, parameter.lsb)
        }

        if let program {
            add(program.bank)
            messages.append(.programChange(program.number))
        }
        if program == nil || program!.bank != bank { add(bank) }
        add(Self.defaults.filter { changed.contains($0.key) }.merging(controllers) { $1 })
        for (parameter, data) in parameters {
            select(parameter)
            add(data)
        }
        // Leave the parameter chosen that later events expect.
        if let selection {
            select(selection)
        } else if !parameters.isEmpty {
            select(Parameter(isRegistered: true, msb: 127, lsb: 127))
        }
        if let bend { messages.append(.pitchBend(bend)) }
        if let aftertouch { messages.append(.channelAftertouch(aftertouch)) }
        return messages
    }
}
