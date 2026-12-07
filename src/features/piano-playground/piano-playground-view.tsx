import { useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { useMidiInput, type MidiStatus } from '@/adapters/midi-input';
import { pressScreenKey } from '@/adapters/touch-input';
import { formatNoteName } from '@/core/music';
import { t } from '@/i18n';
import { PianoKeyboard } from '@/instruments/piano-keyboard';
import { Button } from '@/ui/button';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES, SPACING } from '@/ui/theme';

import { useRecentNotes } from './use-recent-notes';

const OCTAVE = 12;
const MIN_LOW_MIDI = 36;
const MAX_LOW_MIDI = 72;

function describeMidiStatus(status: MidiStatus): string {
  switch (status.kind) {
    case 'connected':
      return t('piano.midi-connected', { names: status.deviceNames.join(', ') });
    case 'waiting':
      return t('piano.midi-waiting');
    case 'unavailable':
      return t('piano.midi-unavailable');
    default:
      return t('piano.midi-off');
  }
}

/** Free play with the screen keyboard and a MIDI keyboard (RF-04, RF-05). */
export function PianoPlaygroundView() {
  const midiStatus = useMidiInput();
  const { history, litMidis } = useRecentNotes();
  const [lowMidi, setLowMidi] = useState(60);

  return (
    <Screen isScrollable>
      <Text style={styles.title}>{t('piano.title')}</Text>
      <Text style={styles.body}>{t('piano.intro')}</Text>
      <Text style={styles.status}>{describeMidiStatus(midiStatus)}</Text>
      <PianoKeyboard
        lowMidi={lowMidi}
        highMidi={lowMidi + OCTAVE + 4}
        highlightedMidis={litMidis}
        onKeyPress={(midi) => pressScreenKey(midi)}
      />
      <View style={styles.row}>
        <Button
          variant="secondary"
          label={t('piano.octave-down')}
          isDisabled={lowMidi <= MIN_LOW_MIDI}
          onPress={() => setLowMidi((value) => value - OCTAVE)}
        />
        <Button
          variant="secondary"
          label={t('piano.octave-up')}
          isDisabled={lowMidi >= MAX_LOW_MIDI}
          onPress={() => setLowMidi((value) => value + OCTAVE)}
        />
      </View>
      <Text style={styles.subtitle}>{t('piano.last-events')}</Text>
      {history.length === 0 ? (
        <Text style={styles.body}>{t('piano.no-events')}</Text>
      ) : (
        history.map((event) => (
          <Text key={`${event.timestampMs}-${event.source}-${event.midi}`} style={styles.event}>
            {t('piano.event', {
              name: formatNoteName(event.midi),
              source: t(`source.${event.source}`),
            })}
          </Text>
        ))
      )}
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: FONT_SIZES.title, fontWeight: '700', color: COLORS.text },
  subtitle: { fontSize: FONT_SIZES.body, fontWeight: '700', color: COLORS.text },
  body: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
  status: { fontSize: FONT_SIZES.small, color: COLORS.primary, fontWeight: '600' },
  row: { flexDirection: 'row', gap: SPACING.sm, justifyContent: 'center' },
  event: { fontSize: FONT_SIZES.body, color: COLORS.text, fontVariant: ['tabular-nums'] },
});
