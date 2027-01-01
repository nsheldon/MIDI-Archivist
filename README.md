# MIDI Archivist

A macOS app for exploring and playing a collection of MIDI files. It shows what is in each file, works out which MIDI standard and sound module it was made for, and plays it on an external synth.

MIDI Archivist began as a Swift rewrite of [MIDI File Examiner](https://github.com/nsheldon/MIDI-File-Examiner), a Python app and command-line tool. It is now a separate project, and its history includes that app's. It has no command-line tool.

## Features

### Files
- Open files or whole folders, with subfolders up to 6 levels deep, from the Open dialog or by dragging them onto the window.
- Filter the list by standard, assumed standard, warnings and karaoke. Search for text in file names, lyrics, track names and patch names. The Advanced window also filters by length, notes, tempo, key, time signature, controllers, SysEx bytes and more.
- Open many files with damaged or nonstandard data. A warning says what was repaired.
- Double-click a file to play it, or choose another app in Settings to open it in. macOS only allows this for apps that say they open MIDI files. Control-click one to show it in the Finder.

### Details
- Detects GM, GM2, Roland GS and Yamaha XG, and the oldest Sound Canvas or the lowest XG level that has every sound the song uses.
- Names patches and drum kits, including GM2, GS and XG variations, from lists checked against Roland's and Yamaha's manuals.
- Shows tempo, time signature and key changes, tracks, text, markers, lyrics and statistics.
- Explains SysEx, RPN and NRPN messages from many makers and models.
- Decodes Japanese and accented text, and can translate titles and other text on macOS 15 or later.

### Player
- Plays to any MIDI output, with a second output for files that use two ports. A warning says why a file can't be heard.
- Mutes and solos tracks and channels, with lights that show which ones are sending MIDI. Option-click a channel to solo it.
- Shows karaoke lyrics in time with the music.
- Shows the text and pictures that songs send to the displays of Roland Sound Canvas and Yamaha MU modules.

## Requirements

- macOS 14 or later, on an Apple silicon or Intel Mac
- A MIDI synth, sound module or software synth to hear files. The app makes no sound itself.

## Building

Open `MIDI Archivist.xcodeproj` in Xcode and press Run. To sign it with your own Apple account, choose your team under Signing & Capabilities.

Before you play a file, choose a MIDI output in the MIDI section of Settings.

## Project layout

| Folder | Contents |
|---|---|
| `App` | The SwiftUI app |
| `MIDIArchivistCore` | A Swift package with the parser, analysis, name lists and playback, and their tests |
| `Design` | The app icon as SVG drawings, with simplified ones for 16 and 32 pixels |
| `Tools` | A developer script that compares the parser with MIDI File Examiner's |

Run the tests in Xcode with Command-U, or with `swift test --package-path MIDIArchivistCore`.

## License

MIT. See [LICENSE](LICENSE).
