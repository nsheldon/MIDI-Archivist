/// Converts ticks to seconds.
struct TempoMap: Sendable {
    private struct Segment {
        var tick: Int
        var seconds: Double
        var secondsPerTick: Double
    }

    private var segments: [Segment]

    /// `tempos` can be in any order. Changes on the same tick are in file order, and the last one counts.
    init(timing: MIDIFile.Timing, tempos: [(tick: Int, tempo: Int)]) {
        switch timing {
        case .smpte(let framesPerSecond, let ticksPerFrame):
            // Tempo does not apply here.
            let ticksPerSecond = MIDIFile.Timing.smpteTicksPerSecond(framesPerSecond, ticksPerFrame)
            segments = [Segment(tick: 0, seconds: 0, secondsPerTick: ticksPerSecond > 0 ? 1 / ticksPerSecond : 0)]
        case .ticksPerQuarter(let ticksPerQuarter):
            func secondsPerTick(_ tempo: Int) -> Double {
                ticksPerQuarter > 0 ? Double(tempo) / Double(ticksPerQuarter) / 1_000_000 : 0
            }
            segments = [Segment(tick: 0, seconds: 0, secondsPerTick: secondsPerTick(500_000))]
            let order = tempos.enumerated().sorted { ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset) }
            for (_, change) in order {
                segments.append(Segment(tick: change.tick, seconds: seconds(at: change.tick),
                                        secondsPerTick: secondsPerTick(change.tempo)))
            }
        }
    }

    func seconds(at tick: Int) -> Double {
        // The last segment that starts at or before the tick.
        var low = 0, high = segments.count
        while high - low > 1 {
            let middle = (low + high) / 2
            if segments[middle].tick <= tick { low = middle } else { high = middle }
        }
        return segments[low].seconds + Double(tick - segments[low].tick) * segments[low].secondsPerTick
    }
}
