import es from './es.json';

export type TranslationKey = keyof typeof es;

/** Returns the Spanish UI text for a key. Missing keys fail at compile time. */
export function t(key: TranslationKey): string {
  return es[key];
}
