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
    public var duration: Double { Self.playingTime(of: tracks, timing: timing).duration }

    static func playingTime(of tracks: [MIDITrack], timing: Timing) -> (tempoMap: TempoMap, duration: Double) {
        var cleanEnd: Int?
        var anyEnd = 0
        var tempoChanges: [(tick: Int, tempo: Int)] = []

        for track in tracks {
            var tick = 0
            var isClean = true
            for event in track.events {
                if event.delta > maximumDelta { isClean = false }
                tick += min(event.delta, maximumDelta)
                if case .meta(.tempo(let tempo)) = event.kind { tempoChanges.append((tick, tempo)) }
            }
            anyEnd = max(anyEnd, tick)
            if isClean { cleanEnd = max(cleanEnd ?? 0, tick) }
        }
        let map = TempoMap(timing: timing, tempos: tempoChanges)
        return (map, map.seconds(at: cleanEnd ?? anyEnd))
    }
}

extension MIDIFile.Timing {
    /// Code 29 means 30 fps drop-frame.
    public static func smpteTicksPerSecond(_ framesPerSecond: Int, _ ticksPerFrame: Int) -> Double {
        (framesPerSecond == 29 ? 30_000.0 / 1_001.0 : Double(framesPerSecond)) * Double(ticksPerFrame)
    }
}
