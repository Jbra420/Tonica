/**
 * Writes JSON Schema files to content/schema/ from the zod schemas in src/core/schemas,
 * so Python tools can validate the same formats. Run with `npm run schemas:export`.
 */
import fs from 'node:fs';
import path from 'node:path';

import { z } from 'zod';

import {
  AttemptSchema,
  ExerciseDefinitionSchema,
  NoteEventSchema,
  ProfileSchema,
} from '../src/core/schemas';

const OUTPUT_DIR = path.resolve(__dirname, '../content/schema');

const SCHEMAS = {
  'note-event': NoteEventSchema,
  'exercise-definition': ExerciseDefinitionSchema,
  attempt: AttemptSchema,
  profile: ProfileSchema,
};

fs.mkdirSync(OUTPUT_DIR, { recursive: true });
for (const [name, schema] of Object.entries(SCHEMAS)) {
  const jsonSchema = z.toJSONSchema(schema, { unrepresentable: 'any' });
  const filePath = path.join(OUTPUT_DIR, `${name}.schema.json`);
  fs.writeFileSync(filePath, `${JSON.stringify(jsonSchema, null, 2)}\n`);
  console.log(`wrote ${path.relative(process.cwd(), filePath)}`);
}
