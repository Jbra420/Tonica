import { useContext, type ReactNode } from 'react';
import { ScrollView, StyleSheet, View } from 'react-native';
import { HeaderShownContext } from 'expo-router/react-navigation';
import { SafeAreaView, type Edge } from 'react-native-safe-area-context';

import { COLORS, SPACING } from './theme';

type ScreenProps = { children: ReactNode; isScrollable?: boolean };

const ALL_EDGES: Edge[] = ['top', 'right', 'bottom', 'left'];
/** Below a navigation header the top inset is already taken care of. */
const EDGES_BELOW_HEADER: Edge[] = ['right', 'bottom', 'left'];

/** Safe-area container with the app background and padding. */
export function Screen({ children, isScrollable = false }: ScreenProps) {
  const isHeaderShown = useContext(HeaderShownContext);
  return (
    <SafeAreaView style={styles.safeArea} edges={isHeaderShown ? EDGES_BELOW_HEADER : ALL_EDGES}>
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
