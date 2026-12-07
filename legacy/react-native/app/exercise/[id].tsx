import { useLocalSearchParams, useRouter } from 'expo-router';

import { ExerciseRunnerView } from '@/features/exercise-runner';

export default function ExerciseScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  return <ExerciseRunnerView exerciseId={id} onExit={() => router.back()} />;
}
