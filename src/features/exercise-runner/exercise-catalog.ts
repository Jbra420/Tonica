import { ExerciseDefinitionSchema, type ExerciseDefinition } from '@/core/schemas';

import noteCatch from '../../../content/exercises/ear.note-catch.json';
import pitchDirection from '../../../content/exercises/ear.pitch-direction.json';

/** Raw JSON from content/exercises/. Add new exercise files here. */
const RAW_EXERCISES: unknown[] = [noteCatch, pitchDirection];

/** Every exercise, validated against ExerciseDefinitionSchema when first loaded. */
let cache: ExerciseDefinition[] | null = null;

export function listExercises(): ExerciseDefinition[] {
  cache ??= RAW_EXERCISES.map((raw) => ExerciseDefinitionSchema.parse(raw));
  return cache;
}

export function findExercise(id: string): ExerciseDefinition | null {
  return listExercises().find((exercise) => exercise.id === id) ?? null;
}
