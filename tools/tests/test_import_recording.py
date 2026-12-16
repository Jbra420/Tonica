import json
import wave

import numpy as np
import pytest

from import_recording import import_recording, note_to_midi, read_wav


def test_note_names_in_english_and_spanish():
    assert note_to_midi("E2") == 40
    assert note_to_midi("C#4") == 61
    assert note_to_midi("Sib3") == 58
    assert note_to_midi("Do4") == 60
    assert note_to_midi("la4") == 69
    with pytest.raises(ValueError):
        note_to_midi("H2")


def write_stereo_24bit(path, samples, rate):
    ints = np.round(samples * (2**23 - 1)).astype(np.int32)
    frames = bytearray()
    for value in ints:
        b = int(value).to_bytes(4, "little", signed=True)[:3]
        frames += b + b  # left and right
    with wave.open(str(path), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(3)
        w.setframerate(rate)
        w.writeframes(bytes(frames))


def test_import_trims_silence_and_writes_mono_16_bit(tmp_path):
    rate = 8000
    time = np.arange(rate) / rate
    tone = 0.5 * np.sin(2 * np.pi * 110 * time)
    signal = np.concatenate([np.zeros(rate), tone, np.zeros(rate)])
    source = tmp_path / "take.wav"
    write_stereo_24bit(source, signal, rate)

    out = import_recording(source, "A2", "guitar", label="ruido", folder=tmp_path / "fixtures")

    assert out.name == "real-guitar-a2-ruido.wav"
    samples, out_rate = read_wav(out)
    assert out_rate == rate
    # One second of tone plus the small margins, not three seconds.
    assert 1.0 <= len(samples) / rate <= 1.2
    with wave.open(str(out)) as w:
        assert (w.getnchannels(), w.getsampwidth()) == (1, 2)
    expected = json.loads(out.with_suffix(".json").read_text())
    assert expected["expectedMidi"] == 45
    assert expected["isSynthetic"] is False


def test_silent_recording_is_rejected(tmp_path):
    source = tmp_path / "silence.wav"
    write_stereo_24bit(source, np.zeros(800), 8000)
    with pytest.raises(ValueError):
        import_recording(source, "E2", "guitar", folder=tmp_path)
