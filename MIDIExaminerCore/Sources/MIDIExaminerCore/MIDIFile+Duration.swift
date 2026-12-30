extension MIDIFile {
    /// True if any delta time exceeds the maximum the MIDI spec allows.
    public var hasOversizedDeltas: Bool {
        tracks.contains { $0.events.contains { $0.delta > Self.maximumDelta } }
    }

    /// Playing time in seconds.
    ///
    /// Oversized deltas are capped, and tracks containing them do not decide
    /// where the song ends unless every track is affected, so one corrupt value
    /// cannot inflate the result.
    public var duration: Double {
        var cleanEnd: Int?
        var anyEnd = 0
        var tempoChanges: [(tick: Int, tempo: Int)] = []

        for track in tracks {
            var tick = 0
            var isClean = true
            for event in track.events {
                if event.delta > Self.maximumDelta { isClean = false }
                tick += min(event.delta, Self.maximumDelta)
                if case .meta(.tempo(let tempo)) = event.kind { tempoChanges.append((tick, tempo)) }
            }
            anyEnd = max(anyEnd, tick)
            if isClean { cleanEnd = max(cleanEnd ?? 0, tick) }
        }
        let endTick = cleanEnd ?? anyEnd

        switch timing {
        case .smpte(let framesPerSecond, let ticksPerFrame):
            // Tempo does not apply here.
            let ticksPerSecond = Timing.smpteTicksPerSecond(framesPerSecond, ticksPerFrame)
            return ticksPerSecond > 0 ? Double(endTick) / ticksPerSecond : 0

        case .ticksPerQuarter(let ticksPerQuarter):
            guard ticksPerQuarter > 0 else { return 0 }
            let order = tempoChanges.enumerated().sorted {
                ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset)
            }
            var seconds = 0.0
            var tempo = 500_000
            var tick = 0
            for (_, change) in order {
                if change.tick >= endTick { break }
                seconds += Double(change.tick - tick) * Double(tempo) / Double(ticksPerQuarter) / 1_000_000
                tick = change.tick
                tempo = change.tempo
            }
            return seconds + Double(endTick - tick) * Double(tempo) / Double(ticksPerQuarter) / 1_000_000
        }
    }
}

extension MIDIFile.Timing {
    /// Code 29 means 30 fps drop-frame.
    public static func smpteTicksPerSecond(_ framesPerSecond: Int, _ ticksPerFrame: Int) -> Double {
        (framesPerSecond == 29 ? 30_000.0 / 1_001.0 : Double(framesPerSecond)) * Double(ticksPerFrame)
    }
}
