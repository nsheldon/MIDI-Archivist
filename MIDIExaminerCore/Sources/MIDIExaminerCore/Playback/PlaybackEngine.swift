import Foundation

/// Plays songs from its own queue, so that a busy interface can't upset the timing.
///
/// Everything mutable is used only on `queue`.
public final class PlaybackEngine: @unchecked Sendable {
    private let queue = DispatchQueue(label: "MIDI playback", qos: .userInteractive)
    private let scheduler: PlaybackScheduler
    private let onChange: @Sendable (PlaybackState) -> Void
    private var timer: (any DispatchSourceTimer)?
    private var reported = PlaybackState()

    /// `onChange` is called on a background queue when playing starts, stops or moves.
    public init(output: some PlaybackOutput & Sendable, onChange: @escaping @Sendable (PlaybackState) -> Void) {
        scheduler = PlaybackScheduler(output: output)
        self.onChange = onChange
    }

    public func load(_ sequence: PlaybackSequence?) { perform { $0.load(sequence) } }
    public func play() { perform { $0.play() } }
    public func pause() { perform { $0.pause() } }
    public func stop() { perform { $0.stop() } }
    public func seek(to position: Double) { perform { $0.seek(to: position) } }
    public func setMix(_ mix: PlaybackMix) { perform { $0.setMix(mix) } }

    /// Changes the output, and picks up from the same place on the new one.
    public func changeOutput(_ change: @escaping @Sendable () -> Void) {
        perform { scheduler in
            let (isPlaying, position) = (scheduler.state.isPlaying, scheduler.state.position(at: scheduler.now))
            scheduler.stop()
            change()
            if position > 0 { scheduler.seek(to: position) }
            if isPlaying { scheduler.play() }
        }
    }

    /// Stops, and waits until the synth has been told. For use when the app quits.
    public func shutDown() {
        queue.sync {
            guard scheduler.state != PlaybackState() || timer != nil else { return }
            scheduler.stop()
            update()
            Thread.sleep(forTimeInterval: PlaybackScheduler.lookahead * 2)
        }
    }

    private func perform(_ command: @escaping @Sendable (PlaybackScheduler) -> Void) {
        queue.async { [self] in
            command(scheduler)
            update()
        }
    }

    private func update() {
        let state = scheduler.state
        if state.isPlaying, timer == nil {
            let timer = DispatchSource.makeTimerSource(flags: .strict, queue: queue)
            timer.schedule(deadline: .now(), repeating: .milliseconds(10), leeway: .milliseconds(1))
            timer.setEventHandler { [weak self] in
                self?.scheduler.advance()
                self?.update()
            }
            timer.resume()
            self.timer = timer
        } else if !state.isPlaying, let timer {
            timer.cancel()
            self.timer = nil
        }
        if state != reported {
            reported = state
            onChange(state)
        }
    }
}
