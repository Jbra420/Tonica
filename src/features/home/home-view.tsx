import { useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { findExercise } from '@/core/exercises';
import { summarizeAttempts } from '@/core/progress';
import type { Instrument } from '@/core/schemas';
import { useAttempts, useProfile } from '@/data';
import { t, type TranslationKey } from '@/i18n';
import { Button } from '@/ui/button';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES } from '@/ui/theme';

export type HomeDestination =
  | { kind: 'exercise'; exerciseId: string }
  | { kind: 'tuner' }
  | { kind: 'piano' }
  | { kind: 'profile' };

const GAME_IDS = ['ear.note-catch', 'ear.pitch-direction'] as const;

function getExerciseTitle(exerciseId: string, instrument: Instrument): string {
  const definition = findExercise(exerciseId);
  if (!definition) return exerciseId;
  const key = definition.titleKeyByInstrument?.[instrument] ?? definition.titleKey;
  return t(key as TranslationKey);
}

/** Home: games, tools and a summary computed from saved attempts (RF-08). */
export function HomeView({ onNavigate }: { onNavigate: (destination: HomeDestination) => void }) {
  const { profile } = useProfile();
  const { attempts } = useAttempts();
  // "Today" and the streak are based on when the home screen was opened.
  const [openedAtMs] = useState(() => Date.now());
  if (!profile) return null;
  const summary = summarizeAttempts(attempts, openedAtMs);
  const { instrument } = profile;

  return (
    <Screen isScrollable>
      <Text style={styles.title}>{t('home.title')}</Text>
      <Text style={styles.subtitle}>
        {t(instrument === 'guitar' ? 'home.greeting-guitar' : 'home.greeting-piano')}
      </Text>

      <View style={styles.card}>
        <Text style={styles.cardTitle}>{t('home.summary-title')}</Text>
        {summary.total.attemptCount === 0 ? (
          <Text style={styles.body}>{t('home.summary-empty')}</Text>
        ) : (
          <>
            <Text style={styles.body}>
              {t('home.summary-total', {
                correct: summary.total.correctCount,
                total: summary.total.attemptCount,
                percent: Math.round(summary.total.accuracy * 100),
              })}
            </Text>
            <Text style={styles.body}>
              {t('home.summary-today', { count: summary.todayCount, streak: summary.streakDays })}
            </Text>
            {Object.entries(summary.byExercise).map(([exerciseId, stats]) => (
              <Text key={exerciseId} style={styles.body}>
                {t('home.summary-exercise', {
                  title: getExerciseTitle(exerciseId, instrument),
                  correct: stats.correctCount,
                  total: stats.attemptCount,
                })}
              </Text>
            ))}
          </>
        )}
      </View>

      <Text style={styles.section}>{t('home.games')}</Text>
      {GAME_IDS.map((exerciseId) => (
        <Button
          key={exerciseId}
          label={getExerciseTitle(exerciseId, instrument)}
          onPress={() => onNavigate({ kind: 'exercise', exerciseId })}
        />
      ))}

      <Text style={styles.section}>{t('home.tools')}</Text>
      <Button
        variant="secondary"
        label={t('home.tuner')}
        onPress={() => onNavigate({ kind: 'tuner' })}
      />
      <Button
        variant="secondary"
        label={t('home.piano')}
        onPress={() => onNavigate({ kind: 'piano' })}
      />
      <Button
        variant="secondary"
        label={t('home.change-profile')}
        onPress={() => onNavigate({ kind: 'profile' })}
      />
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: 32, fontWeight: '700', color: COLORS.text },
  subtitle: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
  section: { fontSize: FONT_SIZES.body, fontWeight: '700', color: COLORS.text, marginTop: 8 },
  card: {
    backgroundColor: COLORS.surface,
    borderColor: COLORS.border,
    borderWidth: 1,
    borderRadius: 12,
    padding: 16,
    gap: 4,
  },
  cardTitle: { fontSize: FONT_SIZES.body, fontWeight: '700', color: COLORS.text },
  body: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
});
