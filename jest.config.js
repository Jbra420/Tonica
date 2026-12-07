/** @type {import('jest').Config} */
module.exports = {
  preset: 'jest-expo',
  testPathIgnorePatterns: ['/node_modules/', '/android/', '/ios/', '/tools/'],
  moduleNameMapper: { '^@/(.*)$': '<rootDir>/src/$1' },
  collectCoverageFrom: ['src/**/*.{ts,tsx}', '!src/**/*.test.{ts,tsx}', '!src/**/test-fixtures.ts'],
  coverageReporters: ['text-summary', 'lcov'],
  coverageThreshold: {
    './src/core/music/': { statements: 80, branches: 80, functions: 80, lines: 80 },
  },
};
