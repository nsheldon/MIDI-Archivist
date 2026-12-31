# AGENTS.md

## Project Scope
- MIDI Archivist is a native macOS app, written in Swift and SwiftUI, for exploring and playing MIDI files.
- It began as a rewrite of the Python app MIDI File Examiner, which is a separate project.
- `App/` has the user interface. `MIDIArchivistCore/` is a Swift package with everything else, and its tests.
- `Tools/` has developer scripts that are not part of the app.

## Working Rules
- Keep changes tightly scoped to the user's request.
- Put logic that can be tested without a window in `MIDIArchivistCore`.
- The app supports macOS 14 and later, on Apple silicon and Intel. Check availability before using newer APIs.
- The app is sandboxed and may go on the Mac App Store. Avoid private APIs, and avoid new dependencies unless clearly necessary.
- Do not add resource files to `MIDIArchivistCore`. An incremental Xcode build can leave them out of the app. Keep name lists in Swift files.
- Do not read an `@Environment` object in a `Table` cell. Pass it in instead.

## Versions
- Raise `CURRENT_PROJECT_VERSION`, in both places in `project.pbxproj`, with every commit that changes the app.
- Change `MARKETING_VERSION` only when the user asks.

## Validation
- Run `swift test --package-path MIDIArchivistCore`, and build the app in Xcode or with `xcodebuild`.
- Test on both architectures before a release.
- Never send test MIDI to a real device. Use a virtual destination.
- If a command cannot be run, state that clearly in the final response.

## Editing Guidance
- Update `README.md` when behavior, usage, or setup steps change.
- Keep comments brief and only where the code would otherwise be hard to follow.
- Prefer ASCII unless a file already requires other characters.
