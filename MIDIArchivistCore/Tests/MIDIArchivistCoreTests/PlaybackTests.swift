import Foundation
import Testing
@testable import MIDIArchivistCore

private typealias Events = [(Int, MIDIEvent.Kind)]

/// 480 ticks are half a second at the default tempo.
private func file(_ tracks: [Events], format: Int = 1) -> MIDIFile {
    MIDIFile(format: format, timing: .ticksPerQuarter(480),
             tracks: tracks.map { MIDITrack(events: $0.map { MIDIEvent(delta: $0.0, kind: $0.1) }) }, repairs: [])
}

private func on(_ channel: Int, _ note: Int) -> MIDIEvent.Kind { .channel(channel - 1, .noteOn(note: note, velocity: 100)) }
private func off(_ channel: Int, _ note: Int) -> MIDIEvent.Kind { .channel(channel - 1, .noteOff(note: note, velocity: 0)) }
private func control(_ channel: Int, _ controller: Int, _ value: Int) -> MIDIEvent.Kind {
    .channel(channel - 1, .controlChange(controller: controller, value: value))
}
private func program(_ channel: Int, _ number: Int) -> MIDIEvent.Kind { .channel(channel - 1, .programChange(number)) }
private let gmOn: MIDIEvent.Kind = .sysEx([0x7E, 0x7F, 0x09, 0x01])

/// A synth with a clock that the test moves.
private final class FakeOutput: PlaybackOutput {
    struct Message: Equatable {
        var bytes: [UInt8]
        var output: Int
        var time: Double
    }

    var now = 100.0
    var messages: [Message] = []

    func send(_ bytes: [UInt8], to output: Int, at time: Double) {
        messages.append(Message(bytes: bytes, output: output, time: time))
    }

    /// Messages in playing order.
    var played: [[UInt8]] {
        messages.enumerated().sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }.map(\.element.bytes)
    }

    /// Notes that were started and never stopped.
    var heldNotes: [[UInt8]] {
        var held: [[UInt8]] = []
        for bytes in played {
            let key = [bytes[0] & 0x0F, bytes.count > 1 ? bytes[1] : 0]
            switch bytes[0] >> 4 {
            case 9 where bytes[2] > 0: held.append(key)
            case 8, 9: if let index = held.firstIndex(of: key) { held.remove(at: index) }
            default: break
            }
        }
        return held
    }
}

private struct Player {
    let output = FakeOutput()
    let scheduler: PlaybackScheduler

    init(_ file: MIDIFile, mix: PlaybackMix = PlaybackMix()) throws {
        scheduler = PlaybackScheduler(output: output)
        let sequence: PlaybackSequence = try #require(PlaybackSequence(file))
        scheduler.load(sequence)
        scheduler.setMix(mix)
    }

    func run(_ seconds: Double) {
        let end = output.now + seconds
        while output.now < end {
            output.now = min(output.now + 0.015, end)
            scheduler.advance()
        }
    }

    /// Bytes sent by `action` and the time after it.
    func sent(running seconds: Double = 0, _ action: () -> Void) -> [[UInt8]] {
        output.messages = []
        action()
        run(seconds)
        return output.played
    }
}

@Suite struct PlaybackSequences {
    @Test func followsTempoChanges() throws {
        let sequence = try #require(PlaybackSequence(file([
            [(480, .meta(.tempo(microsecondsPerQuarter: 1_000_000)))],
            [(0, on(1, 60)), (480, off(1, 60)), (480, on(1, 62)), (480, off(1, 62))],
        ])))
        #expect(sequence.events.map(\.time) == [0, 0.5, 1.5, 2.5])
        #expect(sequence.duration == 2.5)
        // The tempo track has nothing to play.
        #expect(sequence.tracks.map(\.id) == [1])
        #expect(sequence.tracks[0].channels == [1])
        #expect(sequence.time(of: Lyrics.Syllable(text: "a", track: 0, tick: 960)) == 1.5)
    }

    @Test func typeTwoSongsPlayInTurn() throws {
        let sequence = try #require(PlaybackSequence(file([
            [(0, .meta(.tempo(microsecondsPerQuarter: 1_000_000))), (0, on(1, 60)), (480, off(1, 60))],
            [(0, on(2, 60)), (480, off(2, 60))],
        ], format: 2)))
        #expect(sequence.events.map(\.time) == [0, 1, 1, 1.5])
        #expect(sequence.duration == 1.5)
    }

    @Test(arguments: [([0, 1], [0, 1]), ([1, 2], [0, 1]), ([1, 1], [0, 0]), ([3, 0], [1, 0])])
    func portsGoToTwoOutputs(ports: [Int], outputs: [Int]) throws {
        let tracks: [Events] = ports.map { [(0, .meta(.port($0))), (0, on(1, 60)), (480, off(1, 60))] }
        // Setup without a port goes to the main output.
        let sequence = try #require(PlaybackSequence(file([[(0, gmOn)]] + tracks)))
        #expect(sequence.events.filter { $0.time == 0 }.map(\.output) == [0] + outputs)
        #expect(sequence.usesSecondOutput == outputs.contains(1))
    }

    @Test func nothingToPlay() {
        #expect(PlaybackSequence(file([[]])) == nil)
        #expect(PlaybackSequence(file([[(480, .meta(.endOfTrack))]])) == nil)
        #expect(PlaybackSequence(file([[(0, on(1, 60))]])) == nil)
    }

    @Test func messageBytes() {
        #expect(ChannelMessage.pitchBend(0).bytes(channel: 2) == [0xE2, 0, 64])
        #expect(ChannelMessage.pitchBend(-8192).bytes(channel: 0) == [0xE0, 0, 0])
        #expect(ChannelMessage.pitchBend(8191).bytes(channel: 0) == [0xE0, 127, 127])
        #expect(ChannelMessage.programChange(5).bytes(channel: 15) == [0xCF, 5])
    }
}

@Suite struct Playing {
    private let song = file([
        [(0, gmOn), (0, program(1, 5)), (0, control(1, 7, 90)), (0, on(1, 60)), (960, off(1, 60)), (0, on(1, 62)), (960, off(1, 62))],
        [(0, program(2, 9)), (0, on(2, 40)), (1920, off(2, 40))],
    ])

    @Test func sendsEverythingOnTime() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(2.5)
        let start = player.output.messages[0].time
        #expect(player.output.messages.prefix(9).map { (($0.time - start) * 1000).rounded() / 1000 } == [0, 0, 0, 0, 0, 0, 1, 1, 2])
        #expect(player.output.messages[0].bytes == [0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7])
        #expect(player.output.heldNotes.isEmpty)
        #expect(!player.scheduler.state.isPlaying)
        #expect(player.scheduler.state.position == 0)
    }

    @Test func neverSendsLate() throws {
        let player = try Player(song)
        player.scheduler.play()
        for _ in 0..<130 {
            player.output.messages = []
            player.run(0.015)
            #expect(player.output.messages.allSatisfy { $0.time > player.output.now })
        }
    }

    @Test func pauseReleasesNotesAndResumes() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(0.52)
        player.scheduler.pause()
        #expect(player.output.heldNotes.isEmpty)
        // It took 0.05 seconds to start and 0.05 to stop.
        #expect(abs(player.scheduler.state.position - 0.52) < 0.001)
        player.run(5)
        let resumed = player.sent(running: 2) { player.scheduler.play() }
        // The settings come back, but the reset isn't repeated.
        #expect(resumed.contains([0xC0, 5]) && resumed.contains([0xB0, 7, 90]))
        #expect(!resumed.contains { $0[0] == 0xF0 })
        #expect(resumed.contains([0x90, 62, 100]) && !resumed.contains([0x90, 60, 100]))
        #expect(player.output.heldNotes.isEmpty)
    }

    @Test func soloedChannelPlaysAlone() throws {
        // One track, as in a type 0 file. Channel 1 holds a note while channel 2 is soloed.
        let player = try Player(file([[(0, on(1, 60)), (0, on(2, 40)), (480, control(1, 7, 50)), (0, on(1, 62)),
                                       (480, off(1, 60)), (0, off(1, 62)), (0, off(2, 40)), (480, on(1, 64)), (480, off(1, 64))]]))
        player.scheduler.play()
        player.run(0.2)
        var mix = PlaybackMix()
        mix.soloedChannel = 2
        let sent = player.sent(running: 0.6) { player.scheduler.setMix(mix) }
        #expect(sent.contains([0x80, 60, 64]) && !sent.contains([0x81, 40, 64]))
        #expect(sent.contains([0xB0, 7, 50]) && !sent.contains { $0[0] == 0x90 })
        #expect(player.sent(running: 1.2) { player.scheduler.setMix(PlaybackMix()) }.contains([0x90, 64, 100]))
        #expect(player.output.heldNotes.isEmpty)
    }

    /// Pausing at any moment must not repeat or skip a note.
    @Test func pausingKeepsEveryNote() throws {
        for step in 0..<56 {
            let player = try Player(song)
            player.scheduler.play()
            player.run(Double(step) * 0.0353)
            player.scheduler.pause()
            player.run(0.2)
            player.scheduler.play()
            player.run(3)
            #expect(player.output.played.filter { $0[0] >> 4 == 9 }.map { $0[1] } == [60, 40, 62])
            #expect(player.output.played.filter { $0[0] == 0xF0 }.count == 1)
        }
    }

    @Test func pausingAtTheEndStartsOver() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(2.04)
        player.scheduler.pause()
        #expect(player.scheduler.state.position == 2)
        #expect(player.sent(running: 0.1) { player.scheduler.play() }.contains([0x90, 60, 100]))
    }

    /// Settings that are still waiting when the song is paused have to be sent when it goes on.
    @Test func interruptedSetupIsRepeated() throws {
        let setup: Events = (0..<100).map { (1, .sysEx([0x41, 0x10, 0x42, 0x12, 0x40, 0x01, UInt8($0), 0, 0])) }
        let player = try Player(file([setup + [(480, on(1, 60)), (480, off(1, 60))]]))
        player.scheduler.seek(to: 0.5)
        player.scheduler.play()
        player.run(0.15)
        player.scheduler.pause()
        player.run(1)
        player.scheduler.play()
        player.run(3)
        let sent = player.output.played.filter { $0[0] == 0xF0 }.map { $0[7] }
        #expect(sent == (0..<100).map(UInt8.init))
    }

    /// A pause can come just after a note was sent for a time that is still to come.
    @Test func pauseNeverLeavesNotesHeld() throws {
        for step in 0..<200 {
            let player = try Player(song)
            player.scheduler.play()
            player.run(Double(step) * 0.0105)
            player.scheduler.pause()
            #expect(player.output.heldNotes.isEmpty)
        }
    }

    @Test func seekingRestoresSettings() throws {
        let player = try Player(song)
        player.scheduler.seek(to: 1.5)
        let sent = player.sent(running: 0.45) { player.scheduler.play() }
        #expect(sent.first == [0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7])
        #expect(sent.contains([0xC0, 5]) && sent.contains([0xC1, 9]))
        // The reset gets time to finish before anything else.
        let times = player.output.messages.map(\.time)
        #expect(times[1] - times[0] >= 0.05)
        // Playing starts once the settings are in place, without the notes before that point.
        #expect(player.scheduler.state.isPlaying && player.scheduler.state.position(at: player.output.now) < 1.8)
        #expect(!sent.contains { $0[0] >> 4 == 9 })
    }

    @Test func seekingBackUndoesLaterSettings() throws {
        let player = try Player(file([[(0, on(1, 60)), (480, off(1, 60)), (0, control(1, 7, 20)), (0, control(1, 1, 99)), (960, on(1, 60)), (480, off(1, 60))]]))
        player.scheduler.play()
        player.run(1)
        let sent = player.sent(running: 0.2) { player.scheduler.seek(to: 0.1) }
        #expect(sent.contains([0xB0, 121, 0]) && sent.contains([0xB0, 7, 100]))
    }

    @Test func stopRewindsAndResetsControllers() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(0.5)
        let sent = player.sent { player.scheduler.stop() }
        #expect(sent.contains([0xB0, 121, 0]) && sent.contains([0xE0, 0, 64]) && sent.contains([0xB0, 7, 100]))
        #expect(player.scheduler.state.position == 0)
        #expect(player.sent(running: 0.1) { player.scheduler.play() }.contains([0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7]))
    }

    /// Changing the volume at the end could be heard while the last notes fade.
    @Test func endKeepsVolume() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(2.5)
        #expect(!player.output.played.contains([0xB0, 121, 0]) && !player.output.played.contains([0xB0, 7, 100]))
        #expect(player.sent(running: 0.1) { player.scheduler.play() }.contains([0xB0, 121, 0]))
    }
}

@Suite struct Mixing {
    /// The first track has settings that the others need.
    private let song = file([
        [(0, gmOn), (0, program(1, 5)), (0, program(2, 6))],
        [(0, on(1, 60)), (960, off(1, 60)), (0, on(1, 61)), (960, off(1, 61))],
        [(0, on(2, 40)), (960, control(2, 7, 50)), (0, off(2, 40)), (0, on(2, 41)), (960, off(2, 41))],
    ])

    private func notes(_ messages: [[UInt8]]) -> Set<UInt8> { Set(messages.filter { $0[0] >> 4 == 9 }.map { $0[1] }) }

    private func play(_ change: (inout PlaybackMix) -> Void) throws -> [[UInt8]] {
        var mix = PlaybackMix()
        change(&mix)
        let player = try Player(song, mix: mix)
        player.scheduler.play()
        player.run(2.5)
        #expect(player.output.heldNotes.isEmpty)
        return player.output.played
    }

    @Test func mutedTrackSendsNothing() throws {
        let sent = try play { $0.mutedTracks = [2] }
        #expect(notes(sent) == [60, 61])
        #expect(!sent.contains([0xB1, 7, 50]) && sent.contains([0xC1, 6]))
    }

    @Test func soloKeepsOtherTracksSettings() throws {
        let sent = try play { $0.soloedTracks = [1] }
        #expect(notes(sent) == [60, 61])
        #expect(sent.contains([0xC0, 5]) && sent.contains([0xB1, 7, 50]) && sent.contains { $0[0] == 0xF0 })
    }

    @Test func muteWinsOverSolo() throws {
        #expect(notes(try play { $0.soloedTracks = [1, 2]; $0.mutedTracks = [1] }) == [40, 41])
    }

    @Test func disabledChannelIsSilent() throws {
        let sent = try play { $0.disabledChannels = [2] }
        #expect(!sent.contains { $0[0] < 0xF0 && $0[0] & 0x0F == 1 })
        #expect(notes(sent) == [60, 61])
    }

    @Test func sysExCanBeTurnedOff() throws {
        let sent = try play { $0.sendsSysEx = false }
        #expect(!sent.contains { $0[0] == 0xF0 })
        #expect(notes(sent) == [60, 61, 40, 41])
    }

    @Test func mutingStopsSoundAndUnmutingCatchesUp() throws {
        let player = try Player(song)
        player.scheduler.play()
        player.run(0.5)
        var mix = PlaybackMix()
        mix.mutedTracks = [2]
        player.scheduler.setMix(mix)
        #expect(player.output.heldNotes == [[0, 60]])
        #expect(player.output.played.last == [0xB1, 120, 0])
        #expect(player.output.played.contains([0x81, 40, 64]))
        player.run(0.8)
        #expect(!player.output.played.contains([0xB1, 7, 50]))
        #expect(player.sent(running: 0.1) { player.scheduler.setMix(PlaybackMix()) }.contains([0xB1, 7, 50]))
        player.run(1.5)
        #expect(!player.output.played.contains { $0[0] == 0x91 })
    }

    @Test func enablingAChannelRestoresItsProgram() throws {
        var mix = PlaybackMix()
        mix.disabledChannels = [1]
        let player = try Player(song, mix: mix)
        player.scheduler.play()
        player.run(0.5)
        let sent = player.sent(running: 0.1) { player.scheduler.setMix(PlaybackMix()) }
        #expect(sent.contains([0xC0, 5]) && !sent.contains([0xC1, 6]))
    }
}

@Suite struct ChannelStates {
    private func messages(_ events: [ChannelMessage], changed: Set<Int> = []) -> [[UInt8]] {
        var state = ChannelState()
        events.forEach { state.apply($0) }
        return state.messages(changed: changed).map { $0.bytes(channel: 0) }
    }

    private func cc(_ controller: Int, _ value: Int) -> ChannelMessage { .controlChange(controller: controller, value: value) }

    @Test func bankComesBeforeItsProgram() {
        #expect(messages([cc(0, 8), cc(32, 1), .programChange(3), cc(0, 9)])
            == [[0xB0, 0, 8], [0xB0, 32, 1], [0xC0, 3], [0xB0, 0, 9], [0xB0, 32, 1]])
    }

    @Test func parametersKeepTheirSelection() {
        #expect(messages([cc(101, 0), cc(100, 0), cc(6, 12), cc(99, 1), cc(98, 32), cc(6, 70)]) == [
            [0xB0, 101, 0], [0xB0, 100, 0], [0xB0, 6, 12],
            [0xB0, 99, 1], [0xB0, 98, 32], [0xB0, 6, 70], [0xB0, 99, 1], [0xB0, 98, 32],
        ])
        // Data without a parameter does nothing.
        #expect(messages([cc(6, 12)]).isEmpty)
    }

    @Test func resetControllers() {
        #expect(messages([cc(7, 80), cc(11, 50), cc(64, 127), .pitchBend(100), cc(121, 0)]) == [[0xB0, 7, 80]])
        #expect(messages([cc(10, 0)], changed: [7, 10]) == [[0xB0, 7, 100], [0xB0, 10, 0]])
    }
}
