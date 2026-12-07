import { useEffect, type ReactNode } from 'react';
import { ActivityIndicator } from 'react-native';

import { setNoiseFloorDb } from '@/adapters/mic-input';
import { useProfile } from '@/data';
import { Screen } from '@/ui/screen';

import { OnboardingView } from './onboarding-view';

/**
 * Shows onboarding until a profile exists, then the app. Also restores the
 * saved noise floor so the mic does not need to calibrate again.
 */
export function ProfileGate({ children }: { children: ReactNode }) {
  const { isLoading, profile } = useProfile();

  useEffect(() => {
    if (profile?.noiseFloorDb !== undefined) setNoiseFloorDb(profile.noiseFloorDb);
  }, [profile?.noiseFloorDb]);

  if (isLoading) {
    return (
      <Screen>
        <ActivityIndicator />
      </Screen>
    );
  }
  if (!profile) return <OnboardingView />;
  return <>{children}</>;
}
