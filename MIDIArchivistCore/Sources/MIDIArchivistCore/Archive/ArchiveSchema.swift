import Foundation

enum ArchiveSchema {
    static var version: Int { upgrades.count + 1 }
    /// Everything for a new library.
    static var sql: String { ([first] + upgrades).joined(separator: "\n") }

    /// What each version adds to the one before, starting with version 2.
    static let upgrades = ["""
        CREATE TABLE fingerprint (
            song_id INTEGER PRIMARY KEY REFERENCES song(id) ON DELETE CASCADE,
            is_compared INTEGER NOT NULL DEFAULT 0,
            data BLOB NOT NULL
        );

        CREATE TABLE song_match (
            first_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            second_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            kind INTEGER NOT NULL,
            evidence TEXT NOT NULL,
            amount INTEGER NOT NULL,
            is_transposed INTEGER NOT NULL,
            PRIMARY KEY (first_id, second_id)
        ) WITHOUT ROWID;
        CREATE INDEX song_match_second ON song_match(second_id);

        CREATE TABLE dismissed_match (
            first_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            second_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            PRIMARY KEY (first_id, second_id)
        ) WITHOUT ROWID;
        CREATE INDEX dismissed_match_second ON dismissed_match(second_id);

        PRAGMA user_version = 2;
        """]

    private static let first = """
        CREATE TABLE song (
            id INTEGER PRIMARY KEY,
            hash BLOB NOT NULL UNIQUE,
            file_name TEXT NOT NULL,
            byte_count INTEGER NOT NULL,
            date_added REAL NOT NULL,
            last_played REAL,
            path TEXT,
            move_target TEXT,

            facts_version INTEGER NOT NULL,
            format INTEGER NOT NULL,
            is_smpte INTEGER NOT NULL,
            duration REAL NOT NULL,
            track_count INTEGER NOT NULL,
            standard TEXT,
            is_standard_assumed INTEGER NOT NULL,
            sound_canvas INTEGER,
            xg_level INTEGER,
            device TEXT,
            file_title TEXT,
            file_copyright TEXT,
            file_languages TEXT NOT NULL,
            file_keywords TEXT NOT NULL,
            has_warnings INTEGER NOT NULL,
            is_karaoke INTEGER NOT NULL,
            tempo_low REAL,
            tempo_high REAL,
            keys TEXT NOT NULL,
            meters TEXT NOT NULL,
            pitch_low INTEGER,
            pitch_high INTEGER,
            velocity_low INTEGER,
            velocity_high INTEGER,
            peak_polyphony INTEGER NOT NULL,
            controllers TEXT NOT NULL,
            has_aftertouch INTEGER NOT NULL,
            has_poly_aftertouch INTEGER NOT NULL,

            title TEXT,
            copyright TEXT,
            language TEXT,
            instruments TEXT,
            genre TEXT,
            sub_genre TEXT,
            album TEXT,
            track_number INTEGER,
            publisher TEXT,
            year TEXT,
            license TEXT,
            source TEXT,
            catalog_number TEXT,
            made_for TEXT,
            made_with TEXT,
            version TEXT,
            rating INTEGER NOT NULL DEFAULT 0,
            needs_review INTEGER NOT NULL DEFAULT 0
        );
        CREATE INDEX song_path ON song(path COLLATE NOCASE);
        CREATE INDEX song_move_target ON song(move_target COLLATE NOCASE) WHERE move_target IS NOT NULL;

        CREATE TABLE song_text (
            song_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            text TEXT NOT NULL
        );
        CREATE INDEX song_text_song ON song_text(song_id);

        CREATE TABLE song_sysex (
            song_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            data BLOB NOT NULL
        );
        CREATE INDEX song_sysex_song ON song_sysex(song_id);

        CREATE TABLE credit (
            song_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            role TEXT NOT NULL,
            position INTEGER NOT NULL,
            name TEXT NOT NULL,
            PRIMARY KEY (song_id, role, position)
        ) WITHOUT ROWID;

        CREATE TABLE keyword (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            name_key TEXT NOT NULL UNIQUE
        );
        CREATE TABLE song_keyword (
            song_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            position INTEGER NOT NULL,
            keyword_id INTEGER NOT NULL REFERENCES keyword(id) ON DELETE CASCADE,
            PRIMARY KEY (song_id, keyword_id)
        ) WITHOUT ROWID;
        CREATE INDEX song_keyword_keyword ON song_keyword(keyword_id);

        CREATE TABLE note (
            song_id INTEGER PRIMARY KEY REFERENCES song(id) ON DELETE CASCADE,
            rtf BLOB,
            plain TEXT NOT NULL
        );

        CREATE TABLE access (
            id INTEGER PRIMARY KEY,
            path TEXT NOT NULL UNIQUE,
            bookmark BLOB NOT NULL
        );
        CREATE TABLE location (
            id INTEGER PRIMARY KEY,
            song_id INTEGER NOT NULL REFERENCES song(id) ON DELETE CASCADE,
            path TEXT NOT NULL UNIQUE,
            access_id INTEGER REFERENCES access(id) ON DELETE SET NULL,
            created REAL,
            modified REAL,
            date_added REAL NOT NULL
        );
        CREATE INDEX location_song ON location(song_id);

        PRAGMA user_version = 1;
        """
}

/// Reading and writing songs. The caller starts a transaction where it needs one.
extension SQLiteDatabase {
    private static func json(_ value: some Encodable) -> String {
        // These are only lists of numbers and text, which always work.
        String(decoding: (try? JSONEncoder().encode(value)) ?? Data("[]".utf8), as: UTF8.self)
    }

    private static func list<Value: Decodable>(_ text: String) -> [Value] {
        (try? JSONDecoder().decode([Value].self, from: Data(text.utf8))) ?? []
    }

    private func factColumns(_ facts: SongFacts) -> [(String, any SQLiteBindable)] {
        [("facts_version", facts.version), ("format", facts.format), ("is_smpte", facts.isSMPTE), ("duration", facts.duration),
         ("track_count", facts.trackCount), ("standard", facts.standard?.rawValue),
         ("is_standard_assumed", facts.isStandardAssumed), ("sound_canvas", facts.soundCanvas?.rawValue),
         ("xg_level", facts.xgLevel), ("device", facts.device), ("file_title", facts.title),
         ("file_copyright", facts.copyright), ("file_languages", Self.json(facts.languages)),
         ("file_keywords", Self.json(facts.keywords)), ("has_warnings", facts.hasWarnings), ("is_karaoke", facts.isKaraoke),
         ("tempo_low", facts.tempo?.low), ("tempo_high", facts.tempo?.high), ("keys", Self.json(facts.keys)),
         ("meters", Self.json(facts.meters)), ("pitch_low", facts.pitch?.low), ("pitch_high", facts.pitch?.high),
         ("velocity_low", facts.velocity?.low), ("velocity_high", facts.velocity?.high),
         ("peak_polyphony", facts.peakPolyphony), ("controllers", Self.json(facts.controllers)),
         ("has_aftertouch", facts.hasAftertouch), ("has_poly_aftertouch", facts.hasPolyAftertouch)]
    }

    private func detailColumns(_ details: ArchiveDetails) -> [(String, any SQLiteBindable)] {
        [("title", details.title), ("copyright", details.copyright), ("language", details.language),
         ("instruments", details.instruments.map { Self.json($0) }), ("genre", details.genre), ("sub_genre", details.subGenre),
         ("album", details.album), ("track_number", details.trackNumber), ("publisher", details.publisher),
         ("year", details.year), ("license", details.license), ("source", details.source),
         ("catalog_number", details.catalogNumber), ("made_for", details.madeFor), ("made_with", details.madeWith),
         ("version", details.version), ("rating", details.rating), ("needs_review", details.needsReview)]
    }

    private func update(_ id: Int64, _ columns: [(String, any SQLiteBindable)]) throws {
        try run("UPDATE song SET \(columns.map { $0.0 + " = ?" }.joined(separator: ", ")) WHERE id = ?",
                values: columns.map(\.1) + [id])
    }

    func insertSong(hash: Data, fileName: String, byteCount: Int, date: Date, facts: SongFacts,
                    details: ArchiveDetails) throws -> Int64 {
        let columns: [(String, any SQLiteBindable)] = [("hash", hash), ("file_name", fileName), ("byte_count", byteCount),
                                                       ("date_added", date)] + factColumns(facts) + detailColumns(details)
        try run("""
            INSERT INTO song (\(columns.map(\.0).joined(separator: ", ")))
            VALUES (\(columns.map { _ in "?" }.joined(separator: ", ")))
            """, values: columns.map(\.1))
        let id = lastInsertedID
        try saveLists(facts, for: id)
        try saveLists(details, for: id)
        return id
    }

    func save(_ facts: SongFacts, for id: Int64) throws {
        try update(id, factColumns(facts))
        try saveLists(facts, for: id)
    }

    func save(_ details: ArchiveDetails, for id: Int64) throws {
        try update(id, detailColumns(details))
        try saveLists(details, for: id)
    }

    private func saveLists(_ facts: SongFacts, for id: Int64) throws {
        try run("DELETE FROM song_text WHERE song_id = ?", id)
        try run("DELETE FROM song_sysex WHERE song_id = ?", id)
        for text in facts.texts { try run("INSERT INTO song_text VALUES (?, ?)", id, text) }
        for data in facts.sysEx { try run("INSERT INTO song_sysex VALUES (?, ?)", id, Data(data)) }
    }

    private func saveLists(_ details: ArchiveDetails, for id: Int64) throws {
        try run("DELETE FROM credit WHERE song_id = ?", id)
        try run("DELETE FROM song_keyword WHERE song_id = ?", id)
        for (role, names) in details.people {
            for (position, name) in names.enumerated() {
                try run("INSERT INTO credit VALUES (?, ?, ?, ?)", id, role.rawValue, position, name)
            }
        }
        for (position, name) in details.keywords.enumerated() {
            try run("""
                INSERT INTO keyword (name, name_key) VALUES (?, ?) ON CONFLICT (name_key) DO UPDATE SET name = excluded.name
                """, name, name.nameKey)
            try run("INSERT INTO song_keyword SELECT ?, ?, id FROM keyword WHERE name_key = ?", id, position, name.nameKey)
        }
    }

    func save(_ fingerprint: MusicFingerprint, for id: Int64) throws {
        try run("INSERT OR REPLACE INTO fingerprint (song_id, data) VALUES (?, ?)", id, fingerprint.data)
    }

    func save(_ pair: SongMatcher.Pair) throws {
        let (evidence, amount, isTransposed) = switch pair.evidence {
        case .sameNotes: ("notes", 100, false)
        case .sharedNotes(let percent): ("patterns", percent, false)
        case .melody(let count, let isTransposed, let hasSameName): (hasSameName ? "name and melody" : "melody", count, isTransposed)
        case .lyrics(let percent): ("lyrics", percent, false)
        }
        try run("INSERT INTO song_match VALUES (?, ?, ?, ?, ?, ?)", pair.first, pair.second, pair.kind.rawValue, evidence, amount, isTransposed)
    }

    /// The matches of one song or of all songs, by the song's ID.
    private func matches(_ id: Int64?) throws -> [Int64: [SongMatch]] {
        var matches: [Int64: [SongMatch]] = [:]
        _ = try rows("""
            SELECT first_id, second_id, kind, evidence, amount, is_transposed, EXISTS (SELECT 1 FROM dismissed_match
                WHERE dismissed_match.first_id = song_match.first_id AND dismissed_match.second_id = song_match.second_id)
            FROM song_match \(id == nil ? "" : "WHERE first_id = ?1 OR second_id = ?1") ORDER BY kind, amount DESC, first_id, second_id
            """, values: [id].compactMap { $0 }) { row in
            guard let kind = SongMatch.Kind(rawValue: row.int(2)) else { return }
            let amount = row.int(4), evidence: SongMatch.Evidence
            switch row.string(3) {
            case "notes": evidence = .sameNotes
            case "patterns": evidence = .sharedNotes(amount)
            case "lyrics": evidence = .lyrics(amount)
            case let name: evidence = .melody(amount, isTransposed: row.bool(5), hasSameName: name == "name and melody")
            }
            for (song, other) in [(row.int64(0), row.int64(1)), (row.int64(1), row.int64(0))] where id == nil || song == id {
                matches[song, default: []].append(SongMatch(id: other, kind: kind, evidence: evidence, isDismissed: row.bool(6)))
            }
        }
        return matches
    }

    func removeUnusedKeywords() throws {
        try run("DELETE FROM keyword WHERE id NOT IN (SELECT keyword_id FROM song_keyword)")
    }

    /// One song, or all of them in the order they were added.
    func songs(_ id: Int64? = nil) throws -> [Song] {
        let filter = id == nil ? "" : "WHERE song_id = ?"
        let values = [id].compactMap { $0 }
        var texts: [Int64: [String]] = [:], sysEx: [Int64: [[UInt8]]] = [:], keywords: [Int64: [String]] = [:]
        var people: [Int64: [ArchiveDetails.Role: [String]]] = [:], locations: [Int64: [Song.Location]] = [:]
        var notes: [Int64: String] = [:]
        _ = try rows("SELECT song_id, text FROM song_text \(filter) ORDER BY rowid", values: values) {
            texts[$0.int64(0), default: []].append($0.string(1))
        }
        _ = try rows("SELECT song_id, data FROM song_sysex \(filter) ORDER BY rowid", values: values) {
            sysEx[$0.int64(0), default: []].append([UInt8]($0.data(1)))
        }
        _ = try rows("SELECT song_id, role, name FROM credit \(filter) ORDER BY song_id, role, position", values: values) {
            guard let role = ArchiveDetails.Role(rawValue: $0.string(1)) else { return }
            people[$0.int64(0), default: [:]][role, default: []].append($0.string(2))
        }
        _ = try rows("""
            SELECT song_id, name FROM song_keyword JOIN keyword ON keyword.id = keyword_id \(filter) ORDER BY song_id, position
            """, values: values) { keywords[$0.int64(0), default: []].append($0.string(1)) }
        _ = try rows("SELECT song_id, plain FROM note \(filter)", values: values) { notes[$0.int64(0)] = $0.string(1) }
        _ = try rows("""
            SELECT song_id, id, path, access_id, created, modified, date_added FROM location \(filter) ORDER BY id
            """, values: values) {
            locations[$0.int64(0), default: []].append(Song.Location(
                id: $0.int64(1), path: $0.string(2), accessID: $0.optional(3, SQLiteDatabase.Row.int64),
                created: $0.optional(4, SQLiteDatabase.Row.date), modified: $0.optional(5, SQLiteDatabase.Row.date),
                dateAdded: $0.date(6)))
        }

        let matches = try matches(id)
        return try rows("""
            SELECT id, file_name, byte_count, date_added, last_played, path,
                facts_version, format, is_smpte, duration, track_count, standard, is_standard_assumed, sound_canvas, xg_level,
                device, file_title, file_copyright, file_languages, file_keywords, has_warnings, is_karaoke, tempo_low,
                tempo_high, keys, meters, pitch_low, pitch_high, velocity_low, velocity_high, peak_polyphony, controllers,
                has_aftertouch, has_poly_aftertouch,
                title, copyright, language, instruments, genre, sub_genre, album, track_number, publisher, year, license,
                source, catalog_number, made_for, made_with, version, rating, needs_review, hash
            FROM song \(id == nil ? "" : "WHERE id = ?") ORDER BY id
            """, values: values) { row in
            let id = row.int64(0)
            func text(_ column: Int) -> String? { row.optional(column, SQLiteDatabase.Row.string) }
            func int(_ column: Int) -> Int? { row.optional(column, SQLiteDatabase.Row.int) }
            func range(_ column: Int) -> SongFacts.Range<Int>? {
                row.isNull(column) ? nil : .init(low: row.int(column), high: row.int(column + 1))
            }
            let facts = SongFacts(
                version: row.int(6), format: row.int(7), isSMPTE: row.bool(8), duration: row.double(9), trackCount: row.int(10),
                standard: text(11).flatMap(MIDIStandard.init), isStandardAssumed: row.bool(12),
                soundCanvas: int(13).flatMap(SoundCanvas.init), xgLevel: int(14), device: text(15), title: text(16),
                copyright: text(17), languages: Self.list(row.string(18)), keywords: Self.list(row.string(19)),
                hasWarnings: row.bool(20), isKaraoke: row.bool(21),
                tempo: row.isNull(22) ? nil : .init(low: row.double(22), high: row.double(23)),
                keys: Self.list(row.string(24)), meters: Self.list(row.string(25)), pitch: range(26), velocity: range(28),
                peakPolyphony: row.int(30), controllers: Self.list(row.string(31)), hasAftertouch: row.bool(32),
                hasPolyAftertouch: row.bool(33), sysEx: sysEx[id] ?? [], texts: texts[id] ?? [])
            var details = ArchiveDetails()
            details.title = text(34)
            details.copyright = text(35)
            details.language = text(36)
            details.instruments = text(37).map { Self.list($0) }
            details.genre = text(38)
            details.subGenre = text(39)
            details.album = text(40)
            details.trackNumber = int(41)
            details.publisher = text(42)
            details.year = text(43)
            details.license = text(44)
            details.source = text(45)
            details.catalogNumber = text(46)
            details.madeFor = text(47)
            details.madeWith = text(48)
            details.version = text(49)
            details.rating = row.int(50)
            details.needsReview = row.bool(51)
            details.people = people[id] ?? [:]
            details.keywords = keywords[id] ?? []
            return Song(id: id, fileName: row.string(1), hash: row.data(52), byteCount: row.int(2), dateAdded: row.date(3),
                        lastPlayed: row.optional(4, SQLiteDatabase.Row.date), libraryPath: text(5), facts: facts, details: details,
                        notes: notes[id] ?? "", locations: locations[id] ?? [], matches: matches[id] ?? [])
        }
    }
}
