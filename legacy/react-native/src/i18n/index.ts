import es from './es.json';

export type TranslationKey = keyof typeof es;

/**
 * Returns the Spanish UI text for a key. `{name}` placeholders are replaced with
 * `params.name`. Missing keys fail at compile time.
 */
export function t(key: TranslationKey, params?: Record<string, string | number>): string {
  const text: string = es[key];
  if (!params) return text;
  return text.replace(/\{(\w+)\}/g, (match, name: string) =>
    name in params ? String(params[name]) : match,
  );
}
