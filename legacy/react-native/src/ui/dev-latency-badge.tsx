import { StyleSheet, Text, View } from 'react-native';

import { t } from '@/i18n';

import { COLORS, FONT_SIZES, SPACING } from './theme';

type DevLatencyBadgeProps = {
  stats: { averageMs: number; p95Ms: number; lastMs: number; count: number } | null;
};

/** Capture -> NoteEvent latency. Only rendered in development builds. */
export function DevLatencyBadge({ stats }: DevLatencyBadgeProps) {
  if (!__DEV__) return null;
  return (
    <View style={styles.badge}>
      <Text style={styles.text}>
        {stats
          ? t('dev.latency', {
              average: stats.averageMs.toFixed(0),
              p95: stats.p95Ms.toFixed(0),
              last: stats.lastMs.toFixed(0),
              count: stats.count,
            })
          : t('dev.latency-empty')}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  badge: {
    alignSelf: 'flex-start',
    backgroundColor: COLORS.text,
    borderRadius: 6,
    paddingHorizontal: SPACING.sm,
    paddingVertical: SPACING.xs,
  },
  text: { color: COLORS.background, fontSize: FONT_SIZES.small, fontVariant: ['tabular-nums'] },
});
