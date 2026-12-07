import Svg, { Line, Path, Text as SvgText } from 'react-native-svg';

import { IN_TUNE_TOLERANCE_CENTS } from '@/core/music';
import { COLORS } from '@/ui/theme';

type CentsNeedleProps = {
  /** -50..50, or null when there is no reading. */
  offsetCents: number | null;
};

const CENTER_X = 150;
const CENTER_Y = 150;
const RADIUS = 120;
/** ±50 cents maps to ±60 degrees. */
const MAX_ANGLE_DEGREES = 60;

function pointAt(cents: number, radius: number) {
  const angle = ((cents / 50) * MAX_ANGLE_DEGREES * Math.PI) / 180;
  return { x: CENTER_X + radius * Math.sin(angle), y: CENTER_Y - radius * Math.cos(angle) };
}

export function CentsNeedle({ offsetCents }: CentsNeedleProps) {
  const clampedCents = Math.max(-50, Math.min(50, offsetCents ?? 0));
  const isInTune = offsetCents !== null && Math.abs(offsetCents) <= IN_TUNE_TOLERANCE_CENTS;
  const tip = pointAt(clampedCents, RADIUS - 10);
  const arcStart = pointAt(-50, RADIUS);
  const arcEnd = pointAt(50, RADIUS);
  const zoneStart = pointAt(-IN_TUNE_TOLERANCE_CENTS, RADIUS);
  const zoneEnd = pointAt(IN_TUNE_TOLERANCE_CENTS, RADIUS);

  return (
    <Svg width="100%" height={170} viewBox="0 0 300 170">
      <Path
        d={`M ${arcStart.x} ${arcStart.y} A ${RADIUS} ${RADIUS} 0 0 1 ${arcEnd.x} ${arcEnd.y}`}
        stroke={COLORS.border}
        strokeWidth={10}
        fill="none"
      />
      <Path
        d={`M ${zoneStart.x} ${zoneStart.y} A ${RADIUS} ${RADIUS} 0 0 1 ${zoneEnd.x} ${zoneEnd.y}`}
        stroke={COLORS.success}
        strokeWidth={10}
        fill="none"
      />
      {[-50, -25, 0, 25, 50].map((cents) => {
        const label = pointAt(cents, RADIUS + 18);
        return (
          <SvgText
            key={cents}
            x={label.x}
            y={label.y + 4}
            fontSize={11}
            fill={COLORS.textMuted}
            textAnchor="middle"
          >
            {cents > 0 ? `+${cents}` : cents}
          </SvgText>
        );
      })}
      {offsetCents !== null && (
        <Line
          x1={CENTER_X}
          y1={CENTER_Y}
          x2={tip.x}
          y2={tip.y}
          stroke={isInTune ? COLORS.success : COLORS.danger}
          strokeWidth={4}
          strokeLinecap="round"
        />
      )}
    </Svg>
  );
}
