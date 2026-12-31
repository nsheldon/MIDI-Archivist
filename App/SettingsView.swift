import MIDIArchivistCore
import SwiftUI

struct SettingsView: View {
    @Bindable var devices: MIDIDevices

    var body: some View {
        Form {
            Section {
                picker("MIDI output", $devices.main, none: "None")
            } footer: {
                note("The synth or sound module that plays your files.")
            }
            Section {
                picker("Second port", $devices.second, none: "Same as MIDI output")
            } footer: {
                note("Some files use two MIDI ports to play more than 16 channels. "
                    + "Choose another output here if your synth has a second port.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
    }

    private func picker(_ title: String, _ choice: Binding<MIDIDevices.Choice?>, none: String) -> some View {
        // Show the saved choice even if it isn't connected or has a new ID.
        let device = devices.device(for: choice.wrappedValue)
        let selection = Binding(get: { device.map { MIDIDevices.Choice(id: $0.id, name: $0.name) } ?? choice.wrappedValue },
                                set: { choice.wrappedValue = $0 })
        return Picker(title, selection: selection) {
            Text(none).tag(MIDIDevices.Choice?.none)
            Divider()
            ForEach(devices.connected) { Text($0.name).tag(Optional(MIDIDevices.Choice(id: $0.id, name: $0.name))) }
            if device == nil, let missing = choice.wrappedValue {
                Text("\(missing.name) (not connected)").tag(Optional(missing))
            }
        }
    }
}
