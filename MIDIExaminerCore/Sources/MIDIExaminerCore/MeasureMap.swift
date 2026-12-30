/// A place in the song. Measures and beats count from 1.
public struct SongPosition: Sendable, Equatable {
    public var measure: Int
    public var beat: Int
    /// Ticks after the beat.
    public var offset: Int

    public init(measure: Int, beat: Int, offset: Int = 0) {
        self.measure = measure
        self.beat = beat
        self.offset = offset
    }
}

/// Converts ticks to measures and beats.
public struct MeasureMap: Sendable {
    private struct Region {
        var start: Int
        var firstMeasure: Int
        var ticksPerBeat: Int
        var ticksPerMeasure: Int
    }

    private var regions: [Region] = []

    /// Returns nil for files with SMPTE timing, which have no beats.
    init?(timing: MIDIFile.Timing, timeSignatures: [Timed<TimeSignature>]) {
        guard case .ticksPerQuarter(let ticksPerQuarter) = timing, ticksPerQuarter > 0 else { return nil }
        // 4/4 until the first time signature.
        var changes = [(tick: 0, numerator: 4, denominator: 4)]
        changes += timeSignatures.map { ($0.tick, $0.value.numerator, $0.value.denominator) }
        for change in changes {
            let ticksPerBeat = max(1, ticksPerQuarter * 4 / max(1, change.denominator))
            var firstMeasure = 1
            if let last = regions.last {
                // A change always starts a new measure, even if the last one is cut short.
                let length = change.tick - last.start
                firstMeasure = last.firstMeasure + (length + last.ticksPerMeasure - 1) / last.ticksPerMeasure
                if length == 0 { regions.removeLast() }
            }
            regions.append(Region(start: change.tick, firstMeasure: firstMeasure, ticksPerBeat: ticksPerBeat,
                                  ticksPerMeasure: ticksPerBeat * max(1, change.numerator)))
        }
    }

    public func position(at tick: Int) -> SongPosition {
        let region = regions.last { $0.start <= tick } ?? regions[0]
        let (measures, rest) = (tick - region.start).quotientAndRemainder(dividingBy: region.ticksPerMeasure)
        return SongPosition(measure: region.firstMeasure + measures, beat: rest / region.ticksPerBeat + 1,
                            offset: rest % region.ticksPerBeat)
    }
}
