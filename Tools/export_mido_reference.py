#!/usr/bin/env python3
"""Export how the Python app, MIDI File Examiner, parses a set of MIDI files, for parity testing.

Usage: export_mido_reference.py FILE_LIST OUTPUT.json

This needs the mido package and a copy of MIDI File Examiner. By default that is
the "MIDI File Examiner" folder next to this project. Set MIDI_FILE_EXAMINER to
use another folder.

FILE_LIST has one MIDI path per line. Run the Swift comparison with:
  MIDI_PARITY_REFERENCE=OUTPUT.json swift test --package-path MIDIArchivistCore

The output contains local file paths, so do not commit it.
"""
import hashlib
import json
import multiprocessing
import os
import sys

_project = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.environ.get("MIDI_FILE_EXAMINER")
                or os.path.join(os.path.dirname(_project), "MIDI File Examiner"))
sys.dont_write_bytecode = True

import mido.midifiles.midifiles as mf
import midi_examiner

# mido drops the delta time of meta events it does not know. Restore it so the
# reference has correct timing, and keep the lost amount for reporting.
_build = mf.build_meta_message
_lost = [0]


def _build_keeping_delta(meta_type, data, delta=0):
    msg = _build(meta_type, data, delta)
    if msg.type == "unknown_meta" and delta:
        _lost[0] += delta
        msg.time = delta
    return msg


mf.build_meta_message = _build_keeping_delta

_TEXT = {"text": 1, "copyright": 2, "track_name": 3, "instrument_name": 4,
         "lyrics": 5, "marker": 6, "cue_marker": 7, "device_name": 9}


def _hex(data):
    return bytes(data).hex()


def describe(m):
    """One canonical line per event; must match canonicalLine in ParityTests.swift."""
    t = m.type
    if t in _TEXT:
        text = m.name if hasattr(m, "name") else m.text
        body = f"text {_TEXT[t]} {_hex(text.encode('latin-1'))}"
    elif t == "unknown_meta":
        kind = "text" if m.type_byte == 8 else "unknown"
        body = f"{kind} {m.type_byte} {_hex(m.data)}"
    elif t in ("sysex", "sequencer_specific"):
        body = f"{t} {_hex(m.data)}"
    elif t == "smpte_offset":
        body = (f"{t} {round(m.frame_rate * 100)} {m.hours} {m.minutes} "
                f"{m.seconds} {m.frames} {m.sub_frames}")
    else:
        names = {
            "note_off": ("channel", "note", "velocity"),
            "note_on": ("channel", "note", "velocity"),
            "polytouch": ("channel", "note", "value"),
            "control_change": ("channel", "control", "value"),
            "program_change": ("channel", "program"),
            "aftertouch": ("channel", "value"),
            "pitchwheel": ("channel", "pitch"),
            "quarter_frame": ("frame_type", "frame_value"),
            "songpos": ("pos",), "song_select": ("song",),
            "sequence_number": ("number",), "channel_prefix": ("channel",),
            "midi_port": ("port",), "set_tempo": ("tempo",),
            "time_signature": ("numerator", "denominator", "clocks_per_click",
                               "notated_32nd_notes_per_beat"),
            "key_signature": ("key",),
        }.get(t, ())
        body = " ".join([t] + [str(getattr(m, n)) for n in names])
    return f"{min(m.time, 1 << 40)} {body}\n"


def export(path):
    _lost[0] = 0
    try:
        mid, clipped, smpte, trimmed, key = midi_examiner._load_midi(path)
    except Exception as e:
        return {"path": path, "error": str(e)}
    lost = sum(m.time for t in mid.tracks for m in t if m.type == "unknown_meta")
    duration = capped = None
    if mid.ticks_per_beat > 0 and mid.tracks:
        duration, capped = midi_examiner._compute_length(mid)
        if not capped and mid.type != 2:
            # _compute_length orders tempo changes on the same tick by value
            # instead of file order, so prefer mido's own playback length.
            duration = mid.length
    return {
        "path": path, "format": mid.type, "division": mid.ticks_per_beat,
        "clipped": clipped, "smpte": smpte, "trimmed": trimmed, "key": key,
        "duration": duration, "capped": capped, "lostTicks": lost,
        "tracks": [{"events": len(t),
                    "sha256": hashlib.sha256("".join(map(describe, t)).encode()).hexdigest()}
                   for t in mid.tracks],
    }


def main():
    with open(sys.argv[1]) as f:
        paths = [line.rstrip("\n") for line in f if line.strip()]
    with multiprocessing.Pool(max(1, (os.cpu_count() or 2) - 3)) as pool:
        results = pool.map(export, paths, chunksize=8)
    with open(sys.argv[2], "w") as f:
        json.dump(results, f)
    failed = sum("error" in r for r in results)
    lost = sum(r.get("lostTicks", 0) > 0 for r in results)
    print(f"{len(results)} files, {failed} unreadable, {lost} with delta time lost by mido")


if __name__ == "__main__":
    main()
