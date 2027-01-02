import Foundation

/// Another song in the library that may have the same music.
public struct SongMatch: Sendable, Equatable {
    public enum Kind: Int, Sendable, CaseIterable, Comparable {
        /// Nearly all of the notes are the same.
        case probablySame = 1
        /// A large part of the notes is the same, as in an excerpt or another arrangement.
        case related
        /// Something in it may come from the other one, such as a melody in another key.
        case derivative

        public static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }
    }

    public enum Evidence: Sendable, Equatable {
        case sameNotes
        /// How much of the note patterns is the same, in percent.
        case sharedNotes(Int)
        /// The number of notes in the longest melody that both have.
        case melody(Int, isTransposed: Bool, hasSameName: Bool)
        /// How much of the words is the same, in percent.
        case lyrics(Int)
    }

    public let id: Song.ID
    public let kind: Kind
    public let evidence: Evidence
    /// Whether the user said that the songs aren't related.
    public let isDismissed: Bool
}

/// Compares all songs of a library with each other.
struct SongMatcher {
    struct Input: Sendable {
        let id: Song.ID
        let fileName: String
        let title: String?
        let duration: Double
        let fingerprint: MusicFingerprint
    }

    struct Pair: Sendable, Equatable {
        let first, second: Song.ID
        let kind: SongMatch.Kind
        let evidence: SongMatch.Evidence
    }

    /// The number of steps in the shortest melody that is looked up.
    static let phraseLength = 10

    /// Two songs, by their positions in the list.
    private struct Key: Hashable {
        let a, b: Int32
    }

    private struct Melodies {
        /// Hashes of the phrases that start at each step. Nil for those that are too simple.
        var phrases: [[UInt32?]] = []
        /// The first place of each phrase.
        var places: [UInt32: (melody: Int, step: Int)] = [:]
        var pitches: [[Int]] = []
    }

    private let songs: [Input]
    private let names: [Set<String>]

    private init(_ songs: [Input]) {
        self.songs = songs
        let names = songs.map { Set([Self.key($0.fileName), $0.title.map(Self.key)].compactMap(\.self).filter { $0.count >= 5 }) }
        // Titles such as the name of a demo version can be in many files.
        let counts = Dictionary(names.joined().map { ($0, 1) }, uniquingKeysWith: +)
        self.names = names.map { $0.filter { counts[$0]! <= 6 } }
    }

    /// Every two songs that belong to one of the kinds. This takes about a second for a thousand songs.
    static func pairs(_ songs: [Input]) throws -> [Pair] {
        let matcher = SongMatcher(songs.sorted { $0.id < $1.id })
        return try matcher.pairs()
    }

    private func pairs() throws -> [Pair] {
        var found: [Key: (SongMatch.Kind, SongMatch.Evidence)] = [:]
        func add(_ key: Key, _ kind: SongMatch.Kind, _ evidence: SongMatch.Evidence) {
            if found[key].map({ kind < $0.0 }) ?? true { found[key] = (kind, evidence) }
        }

        for group in Dictionary(grouping: songs.indices.filter { songs[$0].fingerprint.notes != nil }, by: { songs[$0].fingerprint.notes! }).values {
            for (index, a) in group.enumerated() { for b in group[(index + 1)...] { add(Key(a: Int32(a), b: Int32(b)), .probablySame, .sameNotes) } }
        }
        // A pattern that many songs have says nothing about any two of them.
        for (key, count) in try shared(songs.map(\.fingerprint.patterns), maximum: 60) where count >= 12 {
            let a = songs[Int(key.a)], b = songs[Int(key.b)]
            let sizes = (a.fingerprint.patterns.count, b.fingerprint.patterns.count)
            let part = Double(count) / Double(min(sizes.0, sizes.1)), whole = Double(count) / Double(sizes.0 + sizes.1 - count)
            if whole >= 0.6 {
                add(key, .probablySame, .sharedNotes(Self.percent(whole)))
            } else if part >= 0.6 || (part >= 0.25 && (hasSameName(key) || hasSameLength(key))) {
                add(key, .related, .sharedNotes(Self.percent(part)))
            } else if part >= 0.25 {
                add(key, .derivative, .sharedNotes(Self.percent(part)))
            }
        }
        let melodies = songs.map { Self.melodies($0.fingerprint) }
        for key in try shared(melodies.map { Array($0.places.keys) }, maximum: 40).keys where found[key] == nil {
            try Task.checkCancellation()
            guard let phrase = Self.longestPhrase(melodies[Int(key.a)], melodies[Int(key.b)]) else { continue }
            let hasSameName = hasSameName(key)
            let isTransposed = !phrase.shift.isMultiple(of: 12)
            // A long phrase has to keep changing, or every two songs with the same simple riff would match.
            if (phrase.steps >= 24 && phrase.variety >= 12) || (phrase.steps >= 11 && hasSameName) {
                let isRelated = phrase.steps >= 48 && phrase.variety >= 12 && !isTransposed && hasSameLength(key)
                add(key, isRelated ? .related : .derivative, .melody(phrase.steps + 1, isTransposed: isTransposed, hasSameName: hasSameName))
            }
        }
        for (key, count) in try shared(songs.map(\.fingerprint.words), maximum: 30) {
            let part = Double(count) / Double(min(songs[Int(key.a)].fingerprint.words.count, songs[Int(key.b)].fingerprint.words.count))
            if part >= 0.5 { add(key, .derivative, .lyrics(Self.percent(part))) }
        }
        return found.map { Pair(first: songs[Int($0.key.a)].id, second: songs[Int($0.key.b)].id, kind: $0.value.0, evidence: $0.value.1) }
            .sorted { ($0.first, $0.second) < ($1.first, $1.second) }
    }

    private static func percent(_ part: Double) -> Int { min(Int((part * 100).rounded()), 100) }

    /// How many hashes every two songs share, leaving out those that more than `maximum` songs have.
    private func shared(_ lists: [[UInt32]], maximum: Int) throws -> [Key: Int] {
        var entries: [UInt64] = []
        entries.reserveCapacity(lists.reduce(0) { $0 + $1.count })
        for (index, list) in lists.enumerated() { for hash in list { entries.append(UInt64(hash) << 32 | UInt64(index)) } }
        entries.sort()
        try Task.checkCancellation()
        var counts: [Key: Int] = [:], start = 0
        while start < entries.count {
            var end = start + 1
            while end < entries.count, entries[end] >> 32 == entries[start] >> 32 { end += 1 }
            if 2...maximum ~= end - start {
                for a in start..<end - 1 {
                    for b in a + 1..<end {
                        counts[Key(a: Int32(truncatingIfNeeded: entries[a]), b: Int32(truncatingIfNeeded: entries[b])), default: 0] += 1
                    }
                }
            }
            start = end
        }
        return counts
    }

    private func hasSameLength(_ key: Key) -> Bool {
        let a = songs[Int(key.a)].duration, b = songs[Int(key.b)].duration
        return abs(a - b) <= 0.02 * max(a, b)
    }

    // MARK: Names

    private func hasSameName(_ key: Key) -> Bool { !names[Int(key.a)].isDisjoint(with: names[Int(key.b)]) }

    /// A name without case, accents, signs, numbers and common additions.
    static func key(_ name: String) -> String {
        let additions: Set = ["the", "a", "mid", "midi", "kar", "gm", "gm2", "gs", "xg", "version", "copy", "remix", "theme"]
        return name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .split { !$0.isLetter && !$0.isNumber }.filter { !additions.contains(String($0)) && Int($0) == nil }.joined()
    }

    // MARK: Melodies

    private static func melodies(_ fingerprint: MusicFingerprint) -> Melodies {
        var result = Melodies()
        for (index, melody) in fingerprint.melodies.enumerated() {
            let intervals = melody.steps.map(MusicFingerprint.interval)
            result.pitches.append(intervals.reduce(into: [Int(melody.start)]) { $0.append($0.last! + $1) })
            result.phrases.append((0..<max(melody.steps.count - phraseLength + 1, 0)).map { start in
                let range = start..<start + phraseLength
                if Set(intervals[range]).count < 4 { return nil }
                let hash = UInt32(truncatingIfNeeded: MusicFingerprint.hash(melody.steps[range].lazy.map(Int.init)))
                if result.places[hash] == nil { result.places[hash] = (index, start) }
                return hash
            })
        }
        return result
    }

    /// The longest phrase in both songs, in any key. `shift` is the number of semitones between them.
    private static func longestPhrase(_ a: Melodies, _ b: Melodies) -> (steps: Int, variety: Int, shift: Int)? {
        var best: (steps: Int, variety: Int, shift: Int)?
        for (index, phrases) in a.phrases.enumerated() {
            var start = 0
            while start < phrases.count {
                guard let hash = phrases[start], let place = b.places[hash] else {
                    start += 1
                    continue
                }
                let others = b.phrases[place.melody]
                var count = 1, different: Set = [hash]
                // Simple parts inside a longer phrase are fine.
                while start + count < phrases.count, place.step + count < others.count, phrases[start + count] == others[place.step + count] {
                    if let hash = phrases[start + count] { different.insert(hash) }
                    count += 1
                }
                let steps = count + phraseLength - 1
                if steps > best?.steps ?? 0 {
                    best = (steps, different.count, b.pitches[place.melody][place.step] - a.pitches[index][start])
                }
                start += count
            }
        }
        return best
    }
}
