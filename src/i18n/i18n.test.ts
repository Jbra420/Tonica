import es from './es.json';
import { t } from './index';

describe('t', () => {
  it('returns the Spanish text for a key', () => {
    expect(t('home.title')).toBe('Tónica');
  });

  it('fills {placeholders}', () => {
    expect(t('tuner.string-label', { number: 6 })).toBe('Cuerda 6');
  });

  it('uses keys shaped as screen.element', () => {
    for (const key of Object.keys(es)) {
      expect(key).toMatch(/^[a-z][a-z0-9-]*\.[a-z][a-zA-Z0-9-.]*$/);
    }
  });
});
