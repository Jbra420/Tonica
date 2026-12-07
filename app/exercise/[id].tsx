import { useLocalSearchParams, useRouter } from 'expo-router';

import { ExerciseRunnerView } from '@/features/exercise-runner';

export default function ExerciseScreen() {
  const router = useRouter();
  const { id, instrument } = useLocalSearchParams<{ id: string; instrument?: string }>();
  return (
    <ExerciseRunnerView
      exerciseId={id}
      instrument={instrument === 'guitar' ? 'guitar' : 'piano'}
      onExit={() => router.back()}
    />
  );
}
