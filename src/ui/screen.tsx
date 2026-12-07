import type { ReactNode } from 'react';
import { ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { COLORS, SPACING } from './theme';

type ScreenProps = { children: ReactNode; isScrollable?: boolean };

/** Safe-area container with the app background and padding. */
export function Screen({ children, isScrollable = false }: ScreenProps) {
  return (
    <SafeAreaView style={styles.safeArea}>
      {isScrollable ? (
        <ScrollView contentContainerStyle={styles.content}>{children}</ScrollView>
      ) : (
        <View style={[styles.content, styles.fill]}>{children}</View>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: { flex: 1, backgroundColor: COLORS.background },
  content: { padding: SPACING.lg, gap: SPACING.md },
  fill: { flex: 1 },
});
