import { useRouter } from 'expo-router';
import { StyleSheet, Text } from 'react-native';

import { t } from '@/i18n';
import { Button } from '@/ui/button';
import { Screen } from '@/ui/screen';
import { COLORS, FONT_SIZES } from '@/ui/theme';

export default function HomeScreen() {
  const router = useRouter();
  return (
    <Screen>
      <Text style={styles.title}>{t('home.title')}</Text>
      <Text style={styles.subtitle}>{t('home.subtitle')}</Text>
      <Button label={t('home.tuner')} onPress={() => router.push('/tuner')} />
      <Button label={t('home.piano')} onPress={() => router.push('/piano')} />
    </Screen>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: 32, fontWeight: '700', color: COLORS.text },
  subtitle: { fontSize: FONT_SIZES.body, color: COLORS.textMuted },
});
