import Foundation

/// What is compared to find songs with the same music. It leaves out tempo, volume, sounds and texts.
/// Raise `SongFacts.currentVersion` when this changes.
struct MusicFingerprint: Sendable, Equatable {
    /// The highest notes of one channel in one track.
    struct Melody: Sendable, Equatable {
        /// The first note.
        var start: UInt8
        /// For each of the next notes, the interval and how long it took compared with the one before. See `step`.
        var steps: [UInt16]
    }

    static let patternLength = 8, wordCount = 5

    /// Every note with its time and channel. Nil if there are only a few.
    var notes: UInt64?
    /// Each different series of pitches on a channel, without drums.
    var patterns: [UInt32] = []
    var melodies: [Melody] = []
    /// Each different series of words in the lyrics.
    var words: [UInt32] = []

    private struct Note {
        let time, channel, pitch: Int
    }

    init(_ file: MIDIFile, lyrics: String?) {
        let resolution = if case .ticksPerQuarter(let ticks) = file.timing { Double(max(ticks, 1)) } else { 480.0 }
        var notes: [Note] = []
        for track in file.tracks {
            var tick = 0
            for event in track.events {
                tick += event.delta
                if case .channel(let channel, .noteOn(let pitch, let velocity)) = event.kind, velocity > 0 {
                    // 24 steps per quarter note, so that files with other resolutions can match.
                    notes.append(Note(time: Int((Double(tick) / resolution * 24).rounded()), channel: channel, pitch: pitch))
                }
            }
        }
        notes.sort { ($0.time, $0.channel, $0.pitch) < ($1.time, $1.channel, $1.pitch) }
        if notes.count >= 16 {
            self.notes = Self.hash(notes.lazy.flatMap { [$0.time - notes[0].time, $0.channel, $0.pitch] })
        }

        var patterns: Set<UInt32> = []
        for (channel, notes) in Dictionary(grouping: notes, by: \.channel).sorted(by: { $0.key < $1.key }) where channel != 9 {
            let pitches = notes.map(\.pitch)
            for start in 0..<max(pitches.count - Self.patternLength + 1, 0) {
                let pattern = pitches[start..<start + Self.patternLength]
                if Set(pattern).count >= 3 { patterns.insert(UInt32(truncatingIfNeeded: Self.hash(pattern))) }
            }
            if let melody = Self.melody(notes) { melodies.append(melody) }
        }
        self.patterns = patterns.sorted()
        if let lyrics { words = Self.words(lyrics) }
    }

    private static func melody(_ notes: [Note]) -> Melody? {
        var top: [Note] = []
        for note in notes {
            if let last = top.last, note.time - last.time < 3 {
                // The same chord.
                if note.pitch > last.pitch { top[top.count - 1] = Note(time: last.time, channel: last.channel, pitch: note.pitch) }
            } else {
                top.append(note)
            }
        }
        if top.count <= SongMatcher.phraseLength { return nil }
        let steps = top.indices.dropFirst().map { index in
            let length = top[index].time - top[index - 1].time
            return step(top[index].pitch - top[index - 1].pitch, length, after: index > 1 ? top[index - 1].time - top[index - 2].time : length)
        }
        return Melody(start: UInt8(top[0].pitch), steps: steps)
    }

    /// An interval, and whether its length is much shorter, shorter, the same, longer or much longer than the one before.
    private static func step(_ interval: Int, _ length: Int, after previous: Int) -> UInt16 {
        let change = log2(Double(length) / Double(previous))
        return UInt16((interval + 128) * 5 + [-1.4, -0.45, 0.45, 1.4].count { change >= $0 })
    }

    static func interval(_ step: UInt16) -> Int { Int(step) / 5 - 128 }

    private static func words(_ lyrics: String) -> [UInt32] {
        let words = lyrics.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .split { !$0.isLetter && !$0.isNumber }.map { hash($0.unicodeScalars.map { Int($0.value) }) }
        if words.count < 40 { return [] }
        return Set((0...words.count - wordCount).map { start in
            UInt32(truncatingIfNeeded: hash(words[start..<start + wordCount].map { Int(truncatingIfNeeded: $0) }))
        }).sorted()
    }

    /// The same on every Mac and at every launch, unlike Swift's own hash values.
    static func hash(_ values: some Sequence<Int>) -> UInt64 {
        values.reduce(0xCBF2_9CE4_8422_2325) { result, value in
            var mixed = (result ^ UInt64(bitPattern: Int64(value))) &+ 0x9E37_79B9_7F4A_7C15
            mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
            mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
            return mixed ^ (mixed >> 31)
        }
    }
}

/// How the library stores a fingerprint.
extension MusicFingerprint {
    var data: Data {
        var data = Data()
        func add<Value: FixedWidthInteger>(_ value: Value) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        func add<Value: FixedWidthInteger>(_ values: [Value]) {
            add(UInt32(values.count))
            values.forEach { add($0) }
        }
        add(notes == nil ? UInt8(0) : 1)
        add(notes ?? 0)
        add(patterns)
        add(words)
        add(UInt32(melodies.count))
        for melody in melodies {
            add(melody.start)
            add(melody.steps)
        }
        return data
    }

    /// Nil if the data is damaged.
    init?(_ data: Data) {
        let bytes = [UInt8](data)
        var position = 0, isComplete = true
        func read<Value: FixedWidthInteger>(_: Value.Type) -> Value {
            let size = MemoryLayout<Value>.size
            guard isComplete, position + size <= bytes.count else {
                isComplete = false
                return 0
            }
            defer { position += size }
            return bytes.withUnsafeBytes { Value(littleEndian: $0.loadUnaligned(fromByteOffset: position, as: Value.self)) }
        }
        func list<Value: FixedWidthInteger>(_ type: Value.Type) -> [Value] {
            let count = Int(read(UInt32.self))
            guard isComplete, count <= (bytes.count - position) / MemoryLayout<Value>.size else {
                isComplete = false
                return []
            }
            return (0..<count).map { _ in read(type) }
        }
        let hasNotes = read(UInt8.self) == 1, notes = read(UInt64.self)
        self.notes = hasNotes ? notes : nil
        patterns = list(UInt32.self)
        words = list(UInt32.self)
        for _ in 0..<read(UInt32.self) where isComplete {
            let start = read(UInt8.self)
            melodies.append(Melody(start: start, steps: list(UInt16.self)))
        }
        if !isComplete { return nil }
    }
}
