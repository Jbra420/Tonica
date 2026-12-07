/** @type {import('jest').Config} */
module.exports = {
  preset: 'jest-expo',
  // Same list as jest-expo, plus pitchy (ESM only).
  transformIgnorePatterns: [
    '/node_modules/(?!(.pnpm|react-native|@react-native|@react-native-community|expo|@expo|@expo-google-fonts|react-navigation|@react-navigation|pitchy))',
    '/node_modules/@react-native/babel-preset/',
  ],
  testPathIgnorePatterns: ['/node_modules/', '/android/', '/ios/', '/tools/'],
  moduleNameMapper: { '^@/(.*)$': '<rootDir>/src/$1' },
  collectCoverageFrom: [
    'src/**/*.{ts,tsx}',
    '!src/**/*.test.{ts,tsx}',
    '!src/**/test-fixtures.ts',
    '!src/**/test-wav.ts',
    '!src/**/test-database.ts',
  ],
  coverageDirectory: '<rootDir>/reports/jest-coverage',
  coverageReporters: ['text-summary', 'lcov'],
  coverageThreshold: {
    './src/core/music/': { statements: 80, branches: 80, functions: 80, lines: 80 },
  },
};
