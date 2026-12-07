import { View } from 'react-native';
import Svg, { Circle, Line, Rect, Text as SvgText } from 'react-native-svg';

import { formatNoteName, STANDARD_TUNING, type GuitarString } from '@/core/music';
import { COLORS } from '@/ui/theme';

export type FretMarker = { stringNumber: number; fret: number };

type FretboardProps = {
  tuning?: readonly GuitarString[];
  fretCount?: number;
  highlightedStringNumber?: number;
  markers?: readonly FretMarker[];
};

const LABEL_WIDTH = 44;
const NUT_X = LABEL_WIDTH + 8;
const FRET_WIDTH = 64;
const STRING_GAP = 24;
const TOP = 16;

/**
 * Minimal guitar neck, string 1 (high E) on top like tablature. Pure view: it
 * only highlights what it is told to.
 */
export function Fretboard({
  tuning = STANDARD_TUNING,
  fretCount = 5,
  highlightedStringNumber,
  markers = [],
}: FretboardProps) {
  const width = NUT_X + fretCount * FRET_WIDTH + 8;
  const height = TOP * 2 + (tuning.length - 1) * STRING_GAP;
  const stringY = (index: number) => TOP + index * STRING_GAP;
  const fretCenterX = (fret: number) =>
    fret === 0 ? NUT_X - 14 : NUT_X + (fret - 0.5) * FRET_WIDTH;

  return (
    <View accessible accessibilityRole="image">
      <Svg width="100%" height={height} viewBox={`0 0 ${width} ${height}`}>
        <Rect
          x={NUT_X}
          y={TOP - 6}
          width={fretCount * FRET_WIDTH}
          height={height - 2 * TOP + 12}
          fill="#F3E7D3"
        />
        <Line
          x1={NUT_X}
          x2={NUT_X}
          y1={TOP - 6}
          y2={height - TOP + 6}
          stroke={COLORS.text}
          strokeWidth={4}
        />
        {Array.from({ length: fretCount }, (_, fret) => (
          <Line
            key={`fret-${fret}`}
            x1={NUT_X + (fret + 1) * FRET_WIDTH}
            x2={NUT_X + (fret + 1) * FRET_WIDTH}
            y1={TOP - 6}
            y2={height - TOP + 6}
            stroke={COLORS.textMuted}
            strokeWidth={2}
          />
        ))}
        {tuning.map((guitarString, index) => {
          const isHighlighted = guitarString.stringNumber === highlightedStringNumber;
          return [
            <SvgText
              key={`label-${guitarString.stringNumber}`}
              x={4}
              y={stringY(index) + 5}
              fontSize={14}
              fontWeight={isHighlighted ? 'bold' : 'normal'}
              fill={isHighlighted ? COLORS.primary : COLORS.textMuted}
            >
              {formatNoteName(guitarString.midi)}
            </SvgText>,
            <Line
              key={`string-${guitarString.stringNumber}`}
              x1={NUT_X}
              x2={width - 8}
              y1={stringY(index)}
              y2={stringY(index)}
              stroke={isHighlighted ? COLORS.highlight : COLORS.text}
              strokeWidth={isHighlighted ? 4 : 1 + index * 0.4}
            />,
          ];
        })}
        {markers.map((marker) => {
          const index = tuning.findIndex((s) => s.stringNumber === marker.stringNumber);
          if (index === -1) return null;
          return (
            <Circle
              key={`marker-${marker.stringNumber}-${marker.fret}`}
              cx={fretCenterX(marker.fret)}
              cy={stringY(index)}
              r={9}
              fill={COLORS.primary}
            />
          );
        })}
      </Svg>
    </View>
  );
}
