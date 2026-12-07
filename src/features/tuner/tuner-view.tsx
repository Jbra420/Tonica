import { StyleSheet, Text, View } from 'react-native';

import { useMic, useMicLatencyStats, type MicStatus } from '@/adapters/mic-input';
import { describeStringTuning, formatNoteName } from '@/core/music';
import { t, type TranslationKey } from '@/i18n';
import { Fretboard } from '@/instruments/fretboard';
import { Button } from '@/ui/button';
import { DevLatencyBadge } from '@/ui/dev-latency-badge';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES } from '@/ui/theme';

import { CentsNeedle } from './cents-needle';
import { useTunerReading } from './use-tuner-reading';

const STATUS_KEYS = {
  'in-tune': 'tuner.status-in-tune',
  flat: 'tuner.status-flat',
  sharp: 'tuner.status-sharp',
} as const satisfies Record<string, TranslationKey>;

const SETUP_KEYS: Record<Exclude<MicStatus, 'listening'>, TranslationKey> = {
  idle: 'tuner.intro',
  requesting: 'tuner.requesting',
  calibrating: 'tuner.calibrating',
  denied: 'tuner.denied',
  error: 'tuner.error',
};

/** Chromatic tuner with a string-by-string guide (RF-02, RF-03). */
export function TunerView() {
  const { status, enable } = useMic();
  const canRetry = status === 'idle' || status === 'error' || status === 'denied';

  return (
    <Screen isScrollable>
      <Text style={styles.title}>{t('tuner.title')}</Text>
      {status === 'listening' ? (
        <ListeningTuner />
      ) : (
        <View style={styles.setup}>
          <Text style={styles.body}>{t(SETUP_KEYS[status])}</Text>
          {canRetry && (
            <Button
              label={status === 'idle' ? t('tuner.enable-mic') : t('tuner.retry')}
              onPress={enable}
            />
          )}
        </View>
      )}
    </Screen>
  );
}

function ListeningTuner() {
  const reading = useTunerReading();
  const latencyStats = useMicLatencyStats();
  const stringTuning = reading ? describeStringTuning(reading.midi, reading.offsetCents) : null;
  const signedCents = reading
    ? `${reading.offsetCents >= 0 ? '+' : ''}${reading.offsetCents.toFixed(0)}`
    : '';

  return (
    <View style={styles.listening}>
      <Text style={styles.note} accessibilityLiveRegion="polite">
        {reading ? formatNoteName(reading.midi) : '–'}
      </Text>
      <Text style={styles.body}>
        {reading ? t('tuner.cents', { cents: signedCents }) : t('tuner.waiting')}
      </Text>
      <CentsNeedle offsetCents={reading ? reading.offsetCents : null} />
      {stringTuning && (
        <Text
          style={[
            styles.status,
            { color: stringTuning.status === 'in-tune' ? COLORS.success : COLORS.danger },
          ]}
        >
          {t('tuner.string-label', { number: stringTuning.guitarString.stringNumber })} ·{' '}
          {t(STATUS_KEYS[stringTuning.status])}
        </Text>
      )}
      <Fretboard highlightedStringNumber={stringTuning?.guitarString.stringNumber} />
      <DevLatencyBadge stats={latencyStats} />
    </View>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: FONT_SIZES.title, fontWeight: '700', color: COLORS.text },
  body: { fontSize: FONT_SIZES.body, color: COLORS.textMuted, textAlign: 'center' },
  setup: { gap: 16 },
  listening: { alignItems: 'center', gap: 8 },
  note: { fontSize: FONT_SIZES.display, fontWeight: '700', color: COLORS.text },
  status: { fontSize: FONT_SIZES.body, fontWeight: '600' },
});
