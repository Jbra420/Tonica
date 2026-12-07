import { Pressable, StyleSheet, Text } from 'react-native';

import { COLORS, FONT_SIZES, SPACING } from './theme';

type ButtonProps = {
  label: string;
  onPress: () => void;
  variant?: 'primary' | 'secondary';
  isDisabled?: boolean;
  isSelected?: boolean;
};

export function Button({
  label,
  onPress,
  variant = 'primary',
  isDisabled = false,
  isSelected = false,
}: ButtonProps) {
  const isPrimary = variant === 'primary' || isSelected;
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ disabled: isDisabled, selected: isSelected }}
      disabled={isDisabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.base,
        isPrimary ? styles.primary : styles.secondary,
        (pressed || isDisabled) && styles.dimmed,
      ]}
    >
      <Text style={[styles.label, isPrimary ? styles.primaryLabel : styles.secondaryLabel]}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    paddingVertical: SPACING.md - 2,
    paddingHorizontal: SPACING.lg,
    borderRadius: 12,
    alignItems: 'center',
  },
  primary: { backgroundColor: COLORS.primary },
  secondary: { backgroundColor: COLORS.surface, borderWidth: 1, borderColor: COLORS.border },
  dimmed: { opacity: 0.6 },
  label: { fontSize: FONT_SIZES.body, fontWeight: '600' },
  primaryLabel: { color: COLORS.primaryText },
  secondaryLabel: { color: COLORS.text },
});
