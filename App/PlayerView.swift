import AppKit
import MIDIArchivistCore
import SwiftUI

/// The contents of the player window.
struct PlayerView: View {
    @Bindable var player: Player
    let translator: Translator
    @AppStorage("KaraokeHeight") private var karaokeHeight = 240.0

    private static let minimumKaraokeHeight = 90.0
    private static let minimumTrackListHeight = 155.0

    var body: some View {
        VStack(spacing: 0) {
            if let song = player.song {
                VStack(spacing: 10) {
                    header(song)
                    if let problem = player.outputProblem { OutputWarning(problem: problem) }
                    if let display = song.display {
                        SoundCanvasView(player: player, display: display, activity: song.activity)
                    }
                    if let display = song.muDisplay {
                        MUDisplayView(player: player, display: display, activity: song.activity)
                    }
                    TransportView(player: player, duration: song.sequence.duration)
                }
                .padding(12)
                Divider()
                GeometryReader { area in
                    let limits = Self.minimumKaraokeHeight
                        ... max(Self.minimumKaraokeHeight, area.size.height - Self.minimumTrackListHeight)
                    let height = min(max(karaokeHeight, limits.lowerBound), limits.upperBound)
                    VStack(spacing: 0) {
                        if let karaoke = song.karaoke {
                            KaraokeView(player: player, song: song, timeline: karaoke).frame(height: height)
                            ResizeHandle(height: height, limits: limits) { karaokeHeight = $0 }
                        }
                        ChannelRow(player: player, song: song).padding(.vertical, 8)
                        Divider()
                        TrackList(player: player, song: song, translator: translator)
                    }
                }
                .frame(minHeight: Self.minimumTrackListHeight + (song.karaoke == nil ? 0 : Self.minimumKaraokeHeight))
            } else {
                ContentUnavailableView(player.problem ?? "No File Playing", systemImage: "pianokeys",
                                       description: Text("Choose a file in the list and click Play."))
            }
        }
        .frame(minWidth: 540, minHeight: 380)
        .background(FloatingWindow { player.stop() })
    }

    private func header(_ song: Player.Song) -> some View {
        VStack(spacing: 2) {
            Text(song.name).font(.headline).lineLimit(1).truncationMode(.middle).help(song.name)
            if let output = player.outputName { Text(output).font(.callout).foregroundStyle(.secondary) }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Says why the song can't be heard, and opens the MIDI settings.
struct OutputWarning: View {
    let problem: Player.OutputProblem
    @AppStorage(SettingsTab.key) private var settingsTab = SettingsTab.general
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .symbolRenderingMode(.multicolor)
                .font(.title2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.semibold)
                Text(advice).font(.callout).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button("MIDI Settings\u{2026}") {
                settingsTab = .midi
                openSettings()
            }
        }
        .padding(10)
        .background(.yellow.opacity(0.18), in: .rect(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(.yellow.opacity(0.5)) }
        .accessibilityElement(children: .contain)
    }

    private var title: String {
        switch problem {
        case .notChosen: "No MIDI output is selected"
        case .notConnected(let name): "\(name) isn\u{2019}t connected"
        case .notSending(let name): "MIDI isn\u{2019}t reaching \(name)"
        case .secondNotConnected(let name): "The second port, \(name), isn\u{2019}t connected"
        }
    }

    private var advice: String {
        switch problem {
        case .notChosen: "Choose the synth or app that should play this file."
        case .notConnected: "Connect it, or choose another output."
        case .notSending: "Restart the device or app, or choose another output."
        case .secondNotConnected: "Some parts of this song won\u{2019}t be heard."
        }
    }
}

private struct TransportView: View {
    let player: Player
    let duration: Double
    /// Where the user is dragging the slider to.
    @State private var target: Double?

    var body: some View {
        HStack(spacing: 10) {
            Button("Go to Start", systemImage: "backward.end.fill") { player.seek(to: 0) }
            Button(player.state.isPlaying ? "Pause" : "Play",
                   systemImage: player.state.isPlaying ? "pause.fill" : "play.fill") { player.playOrPause() }
                .keyboardShortcut(.space, modifiers: [])
                .font(.title2)
                .frame(width: 24)
            Button("Stop", systemImage: "stop.fill") { player.stop() }
            TimelineView(.animation(minimumInterval: 1 / 15, paused: !player.state.isPlaying)) { _ in
                let position = min(target ?? player.position, duration)
                HStack {
                    Text(label(position))
                    Slider(value: Binding(get: { position }, set: { target = $0 }), in: 0...duration) { isEditing in
                        if !isEditing, let target { player.seek(to: target) }
                    }
                    .accessibilityLabel("Position")
                    Text(label(duration))
                }
            }
            // Keep showing the target until the song has moved there.
            .onChange(of: player.state) { target = nil }
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .monospacedDigit()
        .disabled(player.outputName == nil)
    }

    private func label(_ seconds: Double) -> String {
        Duration.seconds(seconds.rounded(.down)).formatted(.time(pattern: .minuteSecond))
    }
}

/// The bar between the lyrics and the channels. Drag it to make room for more lines.
private struct ResizeHandle: View {
    let height: Double
    let limits: ClosedRange<Double>
    let onChange: (Double) -> Void
    /// The height when the drag began.
    @State private var start: Double?

    var body: some View {
        Capsule()
            .fill(.tertiary)
            .frame(width: 40, height: 4)
            .frame(maxWidth: .infinity, minHeight: 12)
            .background(.bar)
            .overlay(alignment: .top) { Divider() }
            .overlay(alignment: .bottom) { Divider() }
            .contentShape(.rect)
            .onHover { $0 ? NSCursor.resizeUpDown.push() : NSCursor.pop() }
            // The bar itself moves, so measure the drag in the window.
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { drag in
                    let start = start ?? height
                    self.start = start
                    resize(to: start + drag.translation.height)
                }
                .onEnded { _ in start = nil })
            .help("Drag to resize the lyrics")
            .accessibilityElement()
            .accessibilityLabel("Lyrics height")
            .accessibilityAdjustableAction { resize(to: height + ($0 == .increment ? 40 : -40)) }
    }

    private func resize(to height: Double) { onChange(min(max(height, limits.lowerBound), limits.upperBound)) }
}

/// Turns MIDI channels and SysEx on or off, and shows which ones are busy.
private struct ChannelRow: View {
    @Bindable var player: Player
    let song: Player.Song

    var body: some View {
        HStack(alignment: .top, spacing: 2) {
            Text("Channels").foregroundStyle(.secondary).frame(height: ChipToggleStyle.height).padding(.trailing, 4)
            ForEach(1...16, id: \.self) { channel in
                let isUsed = song.channels.contains(channel), solo = player.mix.soloedChannel
                column(.channel(channel), isUsed: isUsed) {
                    Toggle("\(channel)", isOn: $player.mix.disabledChannels.contains(channel).inverted)
                        .toggleStyle(solo == channel
                            ? ChipToggleStyle(color: .yellow, textColor: .black) { player.solo(channel: channel) }
                            : ChipToggleStyle { player.solo(channel: channel) })
                        .opacity(isUsed && solo != nil && solo != channel ? 0.4 : 1)
                        .help(isUsed ? "Channel \(channel)" + (song.sounds[channel].map { ": \($0)" } ?? "")
                            + "\nOption-click to \(solo == channel ? "hear all channels" : "hear only this channel")"
                            : "This song doesn\u{2019}t use channel \(channel)")
                        .accessibilityLabel("Channel \(channel)")
                        .accessibilityAction(named: "Solo") { player.solo(channel: channel) }
                }
            }
            column(.sysEx, isUsed: song.hasSysEx) {
                Toggle("SysEx", isOn: $player.mix.sendsSysEx)
                    .help(song.hasSysEx ? "Send SysEx messages to the synth" : "This song has no SysEx messages")
            }
            .padding(.leading, 4)
        }
        .toggleStyle(ChipToggleStyle())
        .font(.callout)
        .monospacedDigit()
        .fixedSize()
        .frame(maxWidth: .infinity)
    }

    private func column(_ source: SignalLight.Source, isUsed: Bool, @ViewBuilder toggle: () -> some View) -> some View {
        VStack(spacing: 5) {
            toggle().disabled(!isUsed)
            if isUsed { SignalLight(player: player, activity: song.activity, source: source) }
        }
    }
}

private struct TrackList: View {
    @Bindable var player: Player
    let song: Player.Song
    let translator: Translator

    private var mix: PlaybackMix { player.mix }

    var body: some View {
        List(song.tracks) { track in
            HStack(spacing: 6) {
                Toggle("M", isOn: $player.mix.mutedTracks.contains(track.id))
                    .toggleStyle(ChipToggleStyle(color: .red))
                    .help("Mute this track")
                    .accessibilityLabel("Mute \(track.name)")
                Toggle("S", isOn: $player.mix.soloedTracks.contains(track.id))
                    .toggleStyle(ChipToggleStyle(color: .yellow, textColor: .black))
                    .help("Play only this track and others that are soloed")
                    .accessibilityLabel("Solo \(track.name)")
                SignalLight(player: player, activity: song.activity, source: .track(track.id)).padding(.leading, 4)
                Text("\(track.id)").foregroundStyle(.secondary).frame(width: 22, alignment: .trailing)
                TranslatedText(track.name, translator).lineLimit(1)
                Spacer()
                Text(track.channels).foregroundStyle(.secondary)
            }
            .foregroundStyle(isHeard(track.id) ? .primary : .tertiary)
        }
        .font(.callout)
        .monospacedDigit()
        .alternatingRowBackgrounds()
    }

    private func isHeard(_ track: Int) -> Bool {
        !mix.mutedTracks.contains(track) && (mix.soloedTracks.isEmpty || mix.soloedTracks.contains(track))
    }
}

/// A small button that is filled while it is on.
private struct ChipToggleStyle: ToggleStyle {
    static let height = 19.0

    var color = Color.accentColor
    var textColor = Color.white
    var onOptionClick: (() -> Void)?
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        Button {
            if let onOptionClick, NSApp.currentEvent?.modifierFlags.contains(.option) == true {
                onOptionClick()
            } else {
                configuration.isOn.toggle()
            }
        } label: {
            configuration.label
                .foregroundStyle(!isEnabled ? AnyShapeStyle(.tertiary)
                    : configuration.isOn ? AnyShapeStyle(textColor) : AnyShapeStyle(.secondary))
                .padding(.horizontal, 4)
                .frame(minWidth: 23, minHeight: Self.height)
                .background(configuration.isOn && isEnabled ? AnyShapeStyle(color) : AnyShapeStyle(.quaternary),
                            in: .rect(cornerRadius: 5))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
    }
}

/// Keeps its window above the app's other windows, but not above other apps.
private struct FloatingWindow: NSViewRepresentable {
    let onClose: @MainActor () -> Void

    func makeNSView(context: Context) -> TrackingView { TrackingView(onClose: onClose) }
    func updateNSView(_ view: TrackingView, context: Context) {}

    final class TrackingView: NSView {
        private let onClose: @MainActor () -> Void

        init(onClose: @escaping @MainActor () -> Void) {
            self.onClose = onClose
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { fatalError("Not used") }

        override func viewDidMoveToWindow() {
            let center = NotificationCenter.default
            center.removeObserver(self)
            guard let window else { return }
            window.collectionBehavior.insert(.fullScreenAuxiliary)
            center.addObserver(self, selector: #selector(updateLevel), name: NSApplication.didBecomeActiveNotification, object: nil)
            center.addObserver(self, selector: #selector(updateLevel), name: NSApplication.didResignActiveNotification, object: nil)
            center.addObserver(self, selector: #selector(windowWillClose), name: NSWindow.willCloseNotification, object: window)
            updateLevel()
        }

        @objc private func updateLevel() { window?.level = NSApp.isActive ? .floating : .normal }
        @objc private func windowWillClose() { onClose() }
    }
}

extension Binding<Bool> {
    var inverted: Binding<Bool> { Binding(get: { !wrappedValue }, set: { wrappedValue = !$0 }) }
}
