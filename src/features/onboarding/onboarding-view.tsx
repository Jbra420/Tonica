import { useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { calibrateNoiseFloor, requestMicPermission } from '@/adapters/mic-input';
import { INSTRUMENTS, LEVELS, type Instrument, type Level } from '@/core/schemas';
import { storeProfile } from '@/data';
import { t } from '@/i18n';
import { Button } from '@/ui/button';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES } from '@/ui/theme';

type Step = 'instrument' | 'level' | 'mic';
type MicState = 'idle' | 'calibrating' | 'denied' | 'done';

/** First run: instrument and level (RF-01), mic permission and noise calibration (RF-02). */
export function OnboardingView({ onDone }: { onDone?: () => void }) {
  const [step, setStep] = useState<Step>('instrument');
  const [instrument, setInstrument] = useState<Instrument | null>(null);
  const [level, setLevel] = useState<Level | null>(null);
  const [micState, setMicState] = useState<MicState>('idle');
  const [noiseFloorDb, setNoiseFloorDb] = useState<number | undefined>(undefined);

  async function allowMic() {
    if (!(await requestMicPermission())) {
      setMicState('denied');
      return;
    }
    setMicState('calibrating');
    try {
      setNoiseFloorDb(await calibrateNoiseFloor());
      setMicState('done');
    } catch {
      setMicState('denied');
    }
  }

  async function finish() {
    if (!instrument || !level) return;
    await storeProfile({ instrument, level, noiseFloorDb, createdAtMs: Date.now() });
    onDone?.();
  }

  return (
    <Screen isScrollable>
      <Text style={styles.title}>{t('onboarding.welcome')}</Text>

      {step === 'instrument' && (
        <View style={styles.group}>
          <Text style={styles.question}>{t('onboarding.instrument-question')}</Text>
          {INSTRUMENTS.map((option) => (
            <Button
              key={option}
              variant="secondary"
              isSelected={instrument === option}
              label={t(`onboarding.instrument.${option}`)}
              onPress={() => setInstrument(option)}
            />
          ))}
          <Button
            label={t('onboarding.continue')}
            isDisabled={!instrument}
            onPress={() => setStep('level')}
          />
        </View>
      )}

      {step === 'level' && (
        <View style={styles.group}>
          <Text style={styles.question}>{t('onboarding.level-question')}</Text>
          {LEVELS.map((option) => (
            <Button
              key={option}
              variant="secondary"
              isSelected={level === option}
              label={t(`onboarding.level.${option}`)}
              onPress={() => setLevel(option)}
            />
          ))}
          <Button
            label={t('onboarding.continue')}
            isDisabled={!level}
            onPress={() => setStep('mic')}
          />
          <Button
            variant="secondary"
            label={t('onboarding.back')}
            onPress={() => setStep('instrument')}
          />
        </View>
      )}

      {step === 'mic' && (
        <View style={styles.group}>
          <Text style={styles.question}>{t('onboarding.mic-title')}</Text>
          <Text style={styles.body}>{t('onboarding.mic-body')}</Text>
          {instrument === 'piano' && (
            <Text style={styles.body}>{t('onboarding.mic-body-piano')}</Text>
          )}
          {micState === 'idle' && <Button label={t('onboarding.mic-allow')} onPress={allowMic} />}
          {micState === 'calibrating' && (
            <Text style={styles.body}>{t('onboarding.mic-calibrating')}</Text>
          )}
          {micState === 'denied' && <Text style={styles.body}>{t('onboarding.mic-denied')}</Text>}
          {micState === 'done' && noiseFloorDb !== undefined && (
            <Text style={styles.body}>
              {t('onboarding.mic-done', { noise: Math.round(noiseFloorDb) })}
            </Text>
          )}
          <Button
            label={micState === 'idle' ? t('onboarding.skip') : t('onboarding.finish')}
            variant={micState === 'idle' ? 'secondary' : 'primary'}
            isDisabled={micState === 'calibrating'}
            onPress={finish}
          />
        </View>
      )}
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: FONT_SIZES.title, fontWeight: '700', color: COLORS.text },
  question: { fontSize: FONT_SIZES.body + 2, fontWeight: '700', color: COLORS.text },
  body: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
  group: { gap: 12 },
});
