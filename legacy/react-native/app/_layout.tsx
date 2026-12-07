import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';

import { ProfileGate } from '@/features/onboarding';
import { t } from '@/i18n';
import { COLORS } from '@/ui/theme';

/**
 * Every screen but home gets a header with a back button, so it is always
 * possible to go back on iOS (no system back button). Screens draw their own
 * titles, so the header title stays empty.
 */
export default function RootLayout() {
  return (
    <ProfileGate>
      <Stack
        screenOptions={{
          title: '',
          headerBackTitle: t('common.back'),
          headerTintColor: COLORS.primary,
          headerShadowVisible: false,
          headerStyle: { backgroundColor: COLORS.background },
          contentStyle: { backgroundColor: COLORS.background },
        }}
      >
        <Stack.Screen name="index" options={{ headerShown: false }} />
      </Stack>
      <StatusBar style="auto" />
    </ProfileGate>
  );
}
