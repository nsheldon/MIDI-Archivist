# MIDI Archivist

A macOS app for keeping, exploring and playing a collection of MIDI files. It copies your files into a library sorted by genre and album, shows what is in each file, works out which MIDI standard and sound module it was made for, and plays it on an external synth.

MIDI Archivist began as a Swift rewrite of [MIDI File Examiner](https://github.com/nsheldon/MIDI-File-Examiner), a Python app and command-line tool. It is now a separate project, and its history includes that app's. It has no command-line tool.

## Features

### Library
- Import files or whole folders, with subfolders up to 6 levels deep, from File > Import or by dragging them onto the window. MIDI files that you open from the Finder are imported too.
- Use folder names as genres, sub-genres and albums. For each genre, you choose whether the folders inside it are sub-genres or albums.
- Browse by genre, sub-genre and album in columns above the file list, which scroll sideways as in the Finder. "None" in the Genre column shows the files that have no genre yet.
- Drag files from the list to the Finder, which copies them, or to another app, which opens the file itself. This also works with apps that macOS doesn't let MIDI Archivist open files in.
- Exact copies become one entry that remembers where every copy is, with its dates.
- Find other files with the same music, whatever their names are. The Archive tab lists files that are probably the same, related versions such as excerpts and other arrangements, and possible derivative works, which share a melody in any key, or lyrics. You can mark two files as not related. Nothing is merged or removed by itself.
- Write down details in the Archive tab: writers, performers, publisher, year, keywords, rating, the instruments a file needs and more, with formatted notes. The title, copyright and language come from the file until you change them. It also shows when the original file, and each exact copy of it, was created and modified.
- Rename, merge or delete keywords in the Keywords window (Window > Keywords), and show the files that have one.
- Select several files to edit them together, or drag them onto a genre, sub-genre or album. Control-click one of those to rename it or merge it with another. The library's folders change to match, and Undo works for all of this.
- Keep the files in the library, or turn off copying in Settings and only point to your own files. The app never changes your own files.
- If a file that isn't in the library moves, Locate finds it again. Importing a moved folder again finds all of its files.
- The library is one document that opens with a double-click. Inside it are an SQLite database and the files, in folders by genre and album.

### Files
- Filter the list by standard, assumed standard, warnings, karaoke and the "needs review" mark. Search for text in file names, lyrics, track names, patch names, and your own details and notes. The Advanced window also filters by any detail, year, rating, date added, last played, the dates of the original files, duplicates, length, notes, tempo, key, time signature, controllers, SysEx bytes and more.
- Open many files with damaged or nonstandard data. A warning says what was repaired.
- Double-click a file to play it, or choose another app in Settings to open it in. macOS only allows this for apps that say they open MIDI files. Control-click one to show it in the Finder or remove it from the library.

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
