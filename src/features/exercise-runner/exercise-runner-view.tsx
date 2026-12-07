import { useMemo } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { useMic } from '@/adapters/mic-input';
import { useMidiInput } from '@/adapters/midi-input';
import { pressScreenKey } from '@/adapters/touch-input';
import { findExercise, getCurrentQuestion, type AttemptEvaluation } from '@/core/exercises';
import { formatNoteName } from '@/core/music';
import type { ExerciseDefinition, Instrument } from '@/core/schemas';
import { recordAttempt, useProfile } from '@/data';
import { t, type TranslationKey } from '@/i18n';
import { Button } from '@/ui/button';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES, SPACING } from '@/ui/theme';

import { InstrumentView } from './instrument-view';
import { useExerciseSession, type AttemptListener } from './use-exercise-session';

type ExerciseRunnerViewProps = {
  exerciseId: string;
  onExit: () => void;
};

type RunnerProps = {
  definition: ExerciseDefinition;
  /** From the profile. Decides the instrument view and the note input. */
  instrument: Instrument;
  onAttempt: AttemptListener;
  onExit: () => void;
};

function saveAttempt(attempt: Parameters<AttemptListener>[0]): void {
  recordAttempt(attempt).catch((error: unknown) =>
    console.error('[exercise-runner] could not save attempt', error),
  );
}

/** Generic screen for any exercise JSON (RF-06, RF-07). Attempts are saved locally (RF-08). */
export function ExerciseRunnerView({ exerciseId, onExit }: ExerciseRunnerViewProps) {
  const definition = useMemo(() => findExercise(exerciseId), [exerciseId]);
  const { profile } = useProfile();
  if (!profile) return null;
  if (!definition) {
    return (
      <Screen>
        <Text style={styles.body}>{t('exercise.not-found')}</Text>
        <Button label={t('exercise.back-home')} onPress={onExit} />
      </Screen>
    );
  }
  return (
    <Runner
      definition={definition}
      instrument={profile.instrument}
      onAttempt={saveAttempt}
      onExit={onExit}
    />
  );
}

function titleKeyFor(definition: ExerciseDefinition, instrument: Instrument): TranslationKey {
  return (definition.titleKeyByInstrument?.[instrument] ?? definition.titleKey) as TranslationKey;
}

function Runner({ definition, instrument, onAttempt, onExit }: RunnerProps) {
  const { session, start, replay, answer } = useExerciseSession(definition, instrument, onAttempt);
  const needsMic = definition.kind === 'play-note' && instrument === 'guitar';
  const mic = useMic();
  useMidiInput();

  const title = t(titleKeyFor(definition, instrument));
  const range =
    definition.kind === 'play-note'
      ? definition.noteRanges[instrument]
      : definition.kind === 'choose-answer'
        ? definition.question.range
        : undefined;
  const lowMidi = range?.lowMidi ?? 60;
  const highMidi = range?.highMidi ?? 72;

  if (needsMic && mic.status !== 'listening') {
    return (
      <Screen>
        <Text style={styles.title}>{title}</Text>
        <Text style={styles.body}>{t('exercise.mic-needed')}</Text>
        <Button label={t('exercise.enable-mic')} onPress={mic.enable} />
      </Screen>
    );
  }

  if (!session) {
    return (
      <Screen>
        <Text style={styles.title}>{title}</Text>
        <Text style={styles.body}>{t(definition.instructionsKey as TranslationKey)}</Text>
        <Button label={t('exercise.start')} onPress={start} />
      </Screen>
    );
  }

  if (session.phase === 'finished') {
    return (
      <Screen>
        <Text style={styles.title}>{t('exercise.finished')}</Text>
        <Text style={styles.score}>
          {t('exercise.score', { correct: session.correctCount, total: session.questions.length })}
        </Text>
        <Button label={t('exercise.again')} onPress={start} />
        <Button variant="secondary" label={t('exercise.back-home')} onPress={onExit} />
      </Screen>
    );
  }

  const question = getCurrentQuestion(session);
  const evaluation = session.phase === 'feedback' ? session.lastEvaluation : null;
  const markedMidis =
    evaluation?.expectedMidi !== undefined
      ? [evaluation.expectedMidi]
      : evaluation && question?.kind === 'choose-answer'
        ? question.stimulusMidis
        : [];

  return (
    <Screen isScrollable>
      <Text style={styles.title}>{title}</Text>
      <Text style={styles.body}>
        {t('exercise.progress', { current: session.index + 1, total: session.questions.length })}
      </Text>
      {evaluation ? (
        <Feedback evaluation={evaluation} />
      ) : (
        <Text style={styles.prompt}>
          {question?.kind === 'choose-answer'
            ? t('exercise.pitch-direction.instructions')
            : instrument === 'guitar'
              ? t('exercise.listening')
              : t('exercise.play-key')}
        </Text>
      )}
      {question?.kind === 'choose-answer' && (
        <View style={styles.options}>
          {question.options.map((option) => (
            <Button
              key={option}
              label={t(`exercise.option.${option}` as TranslationKey)}
              isDisabled={session.phase !== 'answering'}
              onPress={() => answer({ kind: 'option', option })}
            />
          ))}
        </View>
      )}
      {definition.kind === 'play-note' && (
        <InstrumentView
          instrument={instrument}
          markedMidis={markedMidis}
          lowMidi={lowMidi}
          highMidi={highMidi}
          onKeyPress={(midi) => pressScreenKey(midi)}
        />
      )}
      <Button variant="secondary" label={t('exercise.replay')} onPress={replay} />
    </Screen>
  );
}

function Feedback({ evaluation }: { evaluation: AttemptEvaluation }) {
  let message = t('exercise.correct');
  if (!evaluation.isCorrect) {
    if (evaluation.correctOption !== undefined) {
      message = t('exercise.wrong-option', {
        expected: t(`exercise.option.${evaluation.correctOption}` as TranslationKey),
      });
    } else if (evaluation.expectedMidi !== undefined && evaluation.receivedMidi !== undefined) {
      const isRightNote = evaluation.expectedMidi % 12 === evaluation.receivedMidi % 12;
      message = isRightNote
        ? t('exercise.out-of-tune', { cents: Math.round(evaluation.offsetCents ?? 0) })
        : t('exercise.wrong-note', {
            expected: formatNoteName(evaluation.expectedMidi, { hasOctave: false }),
            received: formatNoteName(evaluation.receivedMidi, { hasOctave: false }),
          });
    }
  }
  return (
    <Text
      style={[styles.feedback, { color: evaluation.isCorrect ? COLORS.success : COLORS.danger }]}
    >
      {message}
    </Text>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: FONT_SIZES.title, fontWeight: '700', color: COLORS.text },
  body: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
  prompt: { fontSize: FONT_SIZES.body, color: COLORS.text, fontWeight: '600' },
  score: { fontSize: FONT_SIZES.title, color: COLORS.primary, fontWeight: '700' },
  feedback: { fontSize: FONT_SIZES.title, fontWeight: '700' },
  options: { flexDirection: 'row', gap: SPACING.md, justifyContent: 'center' },
});
