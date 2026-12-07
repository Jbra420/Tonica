import { useMemo } from 'react';
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';

import { formatNoteName, listPianoKeys } from '@/core/music';
import { COLORS } from '@/ui/theme';

type PianoKeyboardProps = {
  lowMidi: number;
  highMidi: number;
  /** Keys drawn as pressed (e.g. notes just heard from any source). */
  highlightedMidis?: readonly number[];
  /** Keys marked as the target (e.g. the visual stimulus of an exercise). */
  markedMidis?: readonly number[];
  onKeyPress?: (midi: number) => void;
  /** Show the name on every C (true) or on no key (false). */
  hasLabels?: boolean;
  height?: number;
};

const BLACK_KEY_WIDTH_RATIO = 0.6;
const BLACK_KEY_HEIGHT_RATIO = 0.62;

/**
 * react-native-web waits 50 ms before `onPressIn` and drops taps shorter than
 * that when there is no `onPress`. A key must sound on touch-down, so no delay.
 * (`delayPressIn` only exists on web; native already fires on touch-down.)
 */
const KEY_PRESS_PROPS = Platform.select<object>({ web: { delayPressIn: 0 }, default: {} });

/**
 * On-screen piano (RF-05). A pure view: pressing a key only calls `onKeyPress`;
 * the caller decides what that means (publish a NoteEvent, play a sound…).
 */
export function PianoKeyboard({
  lowMidi,
  highMidi,
  highlightedMidis = [],
  markedMidis = [],
  onKeyPress,
  hasLabels = true,
  height = 180,
}: PianoKeyboardProps) {
  const keys = useMemo(() => listPianoKeys(lowMidi, highMidi), [lowMidi, highMidi]);
  const whiteCount = keys.filter((key) => !key.isBlack).length;
  const whiteWidthPercent = 100 / whiteCount;
  const blackWidthPercent = whiteWidthPercent * BLACK_KEY_WIDTH_RATIO;

  function renderKey(midi: number, isBlack: boolean, style: object) {
    const isHighlighted = highlightedMidis.includes(midi);
    const isMarked = markedMidis.includes(midi);
    const name = formatNoteName(midi);
    return (
      <Pressable
        key={midi}
        accessibilityRole="button"
        accessibilityLabel={name}
        onPressIn={() => onKeyPress?.(midi)}
        {...KEY_PRESS_PROPS}
        style={[
          isBlack ? styles.blackKey : styles.whiteKey,
          style,
          isMarked && styles.marked,
          isHighlighted && styles.highlighted,
        ]}
      >
        {hasLabels && !isBlack && midi % 12 === 0 && <Text style={styles.label}>{name}</Text>}
      </Pressable>
    );
  }

  return (
    <View style={[styles.keyboard, { height }]}>
      <View style={styles.whiteRow}>
        {keys
          .filter((key) => !key.isBlack)
          .map((key) => renderKey(key.midi, false, { width: `${whiteWidthPercent}%` }))}
      </View>
      {keys
        .filter((key) => key.isBlack)
        .map((key) =>
          renderKey(key.midi, true, {
            left: `${(key.whiteIndex + 1) * whiteWidthPercent - blackWidthPercent / 2}%`,
            width: `${blackWidthPercent}%`,
            height: `${BLACK_KEY_HEIGHT_RATIO * 100}%`,
          }),
        )}
    </View>
  );
}

const styles = StyleSheet.create({
  keyboard: { width: '100%', position: 'relative' },
  whiteRow: { flexDirection: 'row', flex: 1 },
  whiteKey: {
    height: '100%',
    backgroundColor: COLORS.keyWhite,
    borderWidth: 1,
    borderColor: COLORS.border,
    borderBottomLeftRadius: 6,
    borderBottomRightRadius: 6,
    justifyContent: 'flex-end',
    alignItems: 'center',
    paddingBottom: 6,
  },
  blackKey: {
    position: 'absolute',
    top: 0,
    backgroundColor: COLORS.keyBlack,
    borderBottomLeftRadius: 4,
    borderBottomRightRadius: 4,
    zIndex: 1,
  },
  marked: { backgroundColor: COLORS.primary },
  highlighted: { backgroundColor: COLORS.highlight },
  label: { fontSize: 11, color: COLORS.textMuted },
});
