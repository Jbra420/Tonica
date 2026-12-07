import fs from 'node:fs';
import path from 'node:path';

import { findExercise, listExercises } from './exercise-catalog';

describe('exercise catalog', () => {
  it('loads and validates every JSON in content/exercises', () => {
    const files = fs
      .readdirSync(path.resolve(__dirname, '../../../content/exercises'))
      .filter((file) => file.endsWith('.json'));
    const ids = listExercises().map((exercise) => exercise.id);
    expect(ids.sort()).toEqual(files.map((file) => file.replace(/\.json$/, '')).sort());
  });

  it('finds exercises by id', () => {
    expect(findExercise('ear.note-catch')?.kind).toBe('play-note');
    expect(findExercise('ear.pitch-direction')?.kind).toBe('choose-answer');
    expect(findExercise('nope')).toBeNull();
  });
});
