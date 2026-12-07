import { useEffect, useState } from 'react';

import type { LatencyStats } from '@/core/audio';

import {
  calibrateNoiseFloor,
  getMicLatencyStats,
  isMicCalibrated,
  requestMicPermission,
  startMicInput,
  stopMicInput,
} from './mic-input';

export type MicStatus = 'idle' | 'requesting' | 'calibrating' | 'listening' | 'denied' | 'error';

/**
 * Mic lifecycle for a screen: asks for permission, calibrates the noise floor
 * the first time (RF-02) and keeps the mic on while the screen is mounted.
 */
export function useMic(): { status: MicStatus; enable: () => Promise<void> } {
  const [status, setStatus] = useState<MicStatus>('idle');

  useEffect(() => {
    if (status !== 'listening') return;
    let isActive = true;
    startMicInput().catch(() => isActive && setStatus('error'));
    return () => {
      isActive = false;
      void stopMicInput();
    };
  }, [status]);

  async function enable(): Promise<void> {
    setStatus('requesting');
    const isGranted = await requestMicPermission();
    if (!isGranted) {
      setStatus('denied');
      return;
    }
    if (!isMicCalibrated()) {
      setStatus('calibrating');
      try {
        await calibrateNoiseFloor();
      } catch {
        setStatus('error');
        return;
      }
    }
    setStatus('listening');
  }

  return { status, enable };
}

/** Polls the latency log twice a second (dev overlay). */
export function useMicLatencyStats(): LatencyStats | null {
  const [stats, setStats] = useState<LatencyStats | null>(null);
  useEffect(() => {
    const timer = setInterval(() => setStats(getMicLatencyStats()), 500);
    return () => clearInterval(timer);
  }, []);
  return stats;
}
