import { useRouter } from 'expo-router';

import { HomeView, type HomeDestination } from '@/features/home';

export default function HomeScreen() {
  const router = useRouter();
  function navigate(destination: HomeDestination) {
    if (destination.kind === 'exercise') router.push(`/exercise/${destination.exerciseId}`);
    else router.push(`/${destination.kind}`);
  }
  return <HomeView onNavigate={navigate} />;
}
