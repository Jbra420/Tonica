import { useRouter } from 'expo-router';

import { OnboardingView } from '@/features/onboarding';

export default function ProfileScreen() {
  const router = useRouter();
  return <OnboardingView onDone={() => router.back()} />;
}
