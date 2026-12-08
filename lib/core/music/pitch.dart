import 'dart:math' as math;

/// Concert pitch: A4 (MIDI 69) = 440 Hz.
const double a4FrequencyHz = 440;
const int a4Midi = 69;

double midiToFrequencyHz(num midi) =>
    a4FrequencyHz * math.pow(2, (midi - a4Midi) / 12).toDouble();

/// The fractional MIDI number of a frequency (69.0 = A4, 69.5 = a
/// quarter tone above).
double frequencyHzToMidi(double frequencyHz) =>
    a4Midi + 12 * math.log(frequencyHz / a4FrequencyHz) / math.ln2;

/// The nearest note to [frequencyHz] and how far from it, in cents
/// (−50..50). Positive cents mean sharp.
({int midi, double offsetCents}) nearestNote(double frequencyHz) {
  final exact = frequencyHzToMidi(frequencyHz);
  final midi = exact.round();
  return (midi: midi, offsetCents: (exact - midi) * 100);
}

/// Cents from [midi]'s exact pitch to [frequencyHz].
double centsFromMidi(double frequencyHz, int midi) =>
    (frequencyHzToMidi(frequencyHz) - midi) * 100;

int pitchClassOf(int midi) => midi % 12;

bool isSamePitchClass(int a, int b) => pitchClassOf(a) == pitchClassOf(b);

/// Octave in scientific pitch notation: MIDI 60 is C4.
int octaveOf(int midi) => midi ~/ 12 - 1;

/// How note names are written.
enum NoteNaming {
  /// C, C♯, D… (English).
  letters,

  /// Do, Do♯, Re… (Spanish fixed-do).
  solfege,
}

const _letterNames = [
  'C', 'C♯', 'D', 'D♯', 'E', 'F', 'F♯', 'G', 'G♯', 'A', 'A♯', 'B', //
];
const _solfegeNames = [
  'Do', 'Do♯', 'Re', 'Re♯', 'Mi', 'Fa', 'Fa♯', 'Sol', 'Sol♯', 'La', 'La♯',
  'Si', //
];

/// "Do" or "C" for [midi], without octave.
String pitchClassName(int midi, {NoteNaming naming = NoteNaming.solfege}) {
  final names = naming == NoteNaming.letters ? _letterNames : _solfegeNames;
  return names[pitchClassOf(midi)];
}

/// "Do4" or "C4". Only for display: notes are always `int midi` in code.
String noteName(int midi, {NoteNaming naming = NoteNaming.solfege}) =>
    '${pitchClassName(midi, naming: naming)}${octaveOf(midi)}';
