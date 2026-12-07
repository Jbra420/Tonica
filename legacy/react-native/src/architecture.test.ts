/**
 * @jest-environment node
 *
 * Guards the layer rules from CLAUDE.md: writes small probe modules in each layer,
 * lints fake importers and checks that ESLint rejects the forbidden imports.
 */
import fs from 'node:fs';
import path from 'node:path';

import { ESLint } from 'eslint';

const ROOT = path.resolve(__dirname, '..');
const PROBE_FILES = [
  'src/core/arch-probe.ts',
  'src/data/arch-probe.ts',
  'src/adapters/arch-probe.ts',
  'src/features/arch-probe-a/index.ts',
  'src/features/arch-probe-b/index.ts',
];

async function lintAt(relativeFilePath: string, code: string): Promise<string[]> {
  // The config is passed in directly because Jest cannot run ESLint's dynamic config import.
  // eslint-disable-next-line @typescript-eslint/no-require-imports
  const config = require('../eslint.config.js');
  const eslint = new ESLint({ cwd: ROOT, overrideConfigFile: true, overrideConfig: config });
  const [result] = await eslint.lintText(code, { filePath: path.join(ROOT, relativeFilePath) });
  return result.messages.map((message) => message.ruleId ?? 'fatal');
}

beforeAll(() => {
  for (const file of PROBE_FILES) {
    fs.mkdirSync(path.dirname(path.join(ROOT, file)), { recursive: true });
    fs.writeFileSync(path.join(ROOT, file), 'export const PROBE = 1;\n');
  }
});

afterAll(() => {
  for (const file of PROBE_FILES) fs.rmSync(path.join(ROOT, file), { force: true });
  fs.rmSync(path.join(ROOT, 'src/features/arch-probe-a'), { recursive: true, force: true });
  fs.rmSync(path.join(ROOT, 'src/features/arch-probe-b'), { recursive: true, force: true });
});

describe('layer rules', () => {
  jest.setTimeout(60_000);

  it('blocks core -> features', async () => {
    const rules = await lintAt('src/core/fake.ts', "export * from '@/features/arch-probe-a';\n");
    expect(rules).toContain('import/no-restricted-paths');
  });

  it('blocks core -> react', async () => {
    const rules = await lintAt('src/core/fake.ts', "export * from 'react';\n");
    expect(rules).toContain('no-restricted-imports');
  });

  it('blocks app -> data', async () => {
    const rules = await lintAt('app/fake.tsx', "export * from '@/data/arch-probe';\n");
    expect(rules).toContain('import/no-restricted-paths');
  });

  it('blocks app -> adapters and adapters -> features', async () => {
    const fromApp = await lintAt('app/fake.tsx', "export * from '@/adapters/arch-probe';\n");
    const fromAdapter = await lintAt(
      'src/adapters/fake.ts',
      "export * from '@/features/arch-probe-a';\n",
    );
    expect(fromApp).toContain('import/no-restricted-paths');
    expect(fromAdapter).toContain('import/no-restricted-paths');
  });

  it('blocks one feature importing another', async () => {
    const rules = await lintAt(
      'src/features/arch-probe-a/fake.ts',
      "export * from '@/features/arch-probe-b';\n",
    );
    expect(rules).toContain('import/no-restricted-paths');
  });

  it('allows features -> core and data -> core', async () => {
    const fromFeature = await lintAt(
      'src/features/arch-probe-a/fake.ts',
      "export * from '@/core/arch-probe';\n",
    );
    const fromData = await lintAt('src/data/fake.ts', "export * from '@/core/arch-probe';\n");
    expect([...fromFeature, ...fromData]).toEqual([]);
  });
});
