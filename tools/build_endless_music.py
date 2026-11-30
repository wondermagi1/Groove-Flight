"""Convert four licensed rhythm-game recordings and build their independent charts."""
from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request, urlopen
import subprocess

from build_expedition_music import ROOT, digest, make_chart, measure_loudness, save

SOURCE = "https://opengameart.org/"
ARTIST = "Tricks & Traps"
LICENSE = "https://creativecommons.org/publicdomain/zero/1.0/"
TRACKS = [
    ("lost_utopia", "Lost Utopia", "7_lost_utopia.wav", 1, 127, "旋律舞曲", "入门",
     (16, (3, None), (0, 1, 2, 2, 1, 0, 1, 2)),
     ((2, 1, 0, 1, 2, 1, 0, 1), (1, 2, 0, 2, 1, 0, 1, 2)),
     ({5, 13}, .56, {4, 12}, {2, 10}), (5, 24)),
    ("mental_corruption", "Mental Corruption", "3_mental_corruption.wav", 2, 150, "暗色合成器", "进阶",
     (16, (2, 3), (1, 1, 0, 2, 1, 1, 2, 0)),
     ((0, 2, 1, 0, 2, 1, 2, 1), (0, 2, 0, 1, 2, 0, 2, 1)),
     ({1, 9}, .50, {4, 12}, {5, 9, 10, 13, 14}), (6, 32)),
    ("ripped_apart", "Ripped Apart", "8_ripped_apart.wav", 2, 174, "急促碎拍", "挑战",
     (24, (3, 1), (0, 2, 1, 2, 0, 1, 2, 1)),
     ((1, 2, 0, 2, 1, 0, 1, 2), (2, 1, 0, 1, 2, 0, 2, 1)),
     ({0, 8}, .38, {4, 12}, {2, 6, 10, 14}), (7, 32)),
    ("celebration_and_fear", "Celebration and Fear", "6_celebration_and_fear.wav", 2, 190, "高速重拍", "挑战",
     (24, (2, 3), (2, 0, 1, 2, 1, 0, 2, 1)),
     ((0, 1, 2, 0, 1, 2, 1, 0), (2, 0, 2, 1, 0, 2, 1, 0)),
     ({1, 9}, .38, {4, 8, 12}, {5, 6, 9, 10, 14}), (7, 36)),
]


def import_song(spec):
    key, title, filename, pack, bpm, mood, difficulty, pattern, responses, gestures, sustain = spec
    source_page = f"{SOURCE}content/free-rhythm-game-music-pack-{pack}"
    download = f"{SOURCE}sites/default/files/{filename}"
    recording = ROOT / "work/v86-music" / filename
    output = ROOT / "audio/authorized/tricks_and_traps" / f"{key}.ogg"
    if not recording.exists():
        request = Request(download, headers={"User-Agent": "GrooveFlight soundtrack importer"})
        with urlopen(request, timeout=100) as response:
            data = response.read()
        if data[:4] != b"RIFF" or data[8:12] != b"WAVE":
            raise ValueError(f"Expected the author's WAV recording at {download}")
        recording.write_bytes(data)
    with recording.open("rb") as source:
        header = source.read(12)
    if header[:4] != b"RIFF" or header[8:12] != b"WAVE" or int.from_bytes(header[4:8], "little") + 8 != recording.stat().st_size:
        raise ValueError(f"Incomplete or invalid WAV recording: {recording}")
    if not output.exists():
        subprocess.run([
            "ffmpeg", "-v", "error", "-y", "-i", str(recording), "-vn", "-ac", "2", "-ar", "44100",
            "-c:a", "libvorbis", "-q:a", "4", str(output),
        ], check=True)
    duration = float(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_entries", "format=duration",
        "-of", "default=nw=1:nk=1", str(output),
    ]))
    row = {
        "id": key, "title": title, "artist": ARTIST, "mood": mood, "difficulty": difficulty,
        "source_page": source_page, "download_url": download, "license": "CC0 1.0", "license_url": LICENSE,
        "retrieved": "2026-11-30", "source_sha256": digest(recording), "sha256": digest(output),
        "runtime": f"res://audio/authorized/tricks_and_traps/{key}.ogg", "duration": duration,
        "chart": f"res://audio/charts/endless/{key}.json", "published_bpm": bpm,
        "conversion": "Full-length stereo Vorbis transcode at original pitch and speed.",
    }
    row.update(measure_loudness(output))
    chart = make_chart(output, row, {
        "pattern": pattern, "responses": responses, "gestures": gestures, "sustain": sustain,
        "previous_gesture_gap": .28 if bpm >= 174 else .34, "hold_start": pattern[0],
    })
    save(ROOT / row["chart"].removeprefix("res://"), chart, indent=None)
    print(title, round(duration, 1), len(chart["events"]), chart["estimated_bpm"], flush=True)
    return row


def main():
    for folder in ("work/v86-music", "audio/authorized/tricks_and_traps", "audio/charts/endless"):
        (ROOT / folder).mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        tracks = list(pool.map(import_song, TRACKS))
    save(ROOT / "audio/ENDLESS_MUSIC.json", {"schema": 1, "revision": "v86", "tracks": tracks})


if __name__ == "__main__":
    main()
