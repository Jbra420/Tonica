import { useEffect, useState } from 'react';

import type { Attempt, Profile } from '@/core/schemas';

import { insertAttempt, listAttempts } from './attempt-repository';
import { getDatabase } from './database';
import { getProfile, saveProfile } from './profile-repository';

type Listener = () => void;
const listeners = new Set<Listener>();

function notify(): void {
  listeners.forEach((listener) => listener());
}

function subscribe(listener: Listener): () => void {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}

export async function loadProfile(): Promise<Profile | null> {
  return getProfile(await getDatabase());
}

export async function storeProfile(profile: Profile): Promise<void> {
  await saveProfile(await getDatabase(), profile);
  notify();
}

/** Saves an answered question locally (RF-08). */
export async function recordAttempt(attempt: Omit<Attempt, 'id'>): Promise<void> {
  await insertAttempt(await getDatabase(), attempt);
  notify();
}

export async function loadAttempts(): Promise<Attempt[]> {
  return listAttempts(await getDatabase());
}

/** Reads `load` now and again after every write to the local store. */
function useStoreValue<T>(load: () => Promise<T>): { isLoading: boolean; value: T | null } {
  const [state, setState] = useState<{ isLoading: boolean; value: T | null }>({
    isLoading: true,
    value: null,
  });
  useEffect(() => {
    let isActive = true;
    const refresh = () => {
      load()
        .then((value) => isActive && setState({ isLoading: false, value }))
        .catch((error: unknown) => {
          console.error('[data] load failed', error);
          if (isActive) setState({ isLoading: false, value: null });
        });
    };
    refresh();
    const unsubscribe = subscribe(refresh);
    return () => {
      isActive = false;
      unsubscribe();
    };
  }, [load]);
  return state;
}

export function useProfile(): { isLoading: boolean; profile: Profile | null } {
  const { isLoading, value } = useStoreValue(loadProfile);
  return { isLoading, profile: value };
}

export function useAttempts(): { isLoading: boolean; attempts: Attempt[] } {
  const { isLoading, value } = useStoreValue(loadAttempts);
  return { isLoading, attempts: value ?? [] };
}
