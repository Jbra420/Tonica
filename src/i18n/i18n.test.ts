import es from './es.json';
import { t } from './index';

describe('t', () => {
  it('returns the Spanish text for a key', () => {
    expect(t('home.title')).toBe('Tónica');
  });

  it('uses keys shaped as screen.element', () => {
    for (const key of Object.keys(es)) {
      expect(key).toMatch(/^[a-z][a-z0-9-]*\.[a-z][a-zA-Z0-9-.]*$/);
    }
  });
});
