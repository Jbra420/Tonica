import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';

import { ProfileGate } from '@/features/onboarding';

export default function RootLayout() {
  return (
    <ProfileGate>
      <Stack screenOptions={{ headerShown: false }} />
      <StatusBar style="auto" />
    </ProfileGate>
  );
}
