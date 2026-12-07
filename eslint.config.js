// https://docs.expo.dev/guides/using-eslint/
const fs = require('node:fs');
const path = require('node:path');
const { defineConfig } = require('eslint/config');
const globals = require('globals');
const expoConfig = require('eslint-config-expo/flat');
const prettierConfig = require('eslint-config-prettier');

const FEATURES_DIR = path.join(__dirname, 'src/features');

/** One zone per feature: a feature may not import from any other feature. */
function buildFeatureIsolationZones() {
  if (!fs.existsSync(FEATURES_DIR)) return [];
  const features = fs
    .readdirSync(FEATURES_DIR, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name);
  return features.map((feature) => ({
    target: `./src/features/${feature}`,
    from: './src/features',
    except: [`./${feature}`],
    message: 'Una feature no puede importar de otra feature.',
  }));
}

/**
 * Layers (each one imports only from the ones below it):
 *   app -> features -> instruments -> ui -> adapters / data -> core
 * adapters wrap native input/output (mic, MIDI, synth); see docs/adr/0002.
 * i18n is shared and may be imported from any layer except core.
 */
const LAYER_ZONES = [
  {
    target: './src/core',
    from: [
      './app',
      './src/features',
      './src/instruments',
      './src/ui',
      './src/data',
      './src/adapters',
      './src/i18n',
    ],
    message: 'core es TypeScript puro: no importa de capas superiores.',
  },
  {
    target: './src/data',
    from: ['./app', './src/features', './src/instruments', './src/ui', './src/adapters'],
    message: 'data solo puede importar de core.',
  },
  {
    target: './src/adapters',
    from: ['./app', './src/features', './src/instruments', './src/ui', './src/data'],
    message: 'adapters solo puede importar de core.',
  },
  {
    target: './src/ui',
    from: ['./app', './src/features', './src/instruments', './src/data', './src/adapters'],
    message: 'ui no importa de features, instruments, data ni adapters.',
  },
  {
    target: './src/instruments',
    from: ['./app', './src/features', './src/data', './src/adapters'],
    message: 'instruments no importa de app, features, data ni adapters.',
  },
  {
    target: './src/features',
    from: ['./app'],
    message: 'features no importa de app.',
  },
  {
    target: './app',
    from: ['./src/data', './src/core', './src/instruments', './src/adapters'],
    message: 'app solo compone piezas de features/ y ui/.',
  },
];

module.exports = defineConfig([
  expoConfig,
  prettierConfig,
  {
    files: ['*.config.js'],
    languageOptions: { globals: globals.node },
  },
  {
    ignores: ['dist/*', 'reports/*', 'android/*', 'ios/*', '.expo/*', 'tools/*', 'workers/*'],
  },
  {
    rules: {
      'import/no-restricted-paths': [
        'error',
        { basePath: __dirname, zones: [...LAYER_ZONES, ...buildFeatureIsolationZones()] },
      ],
    },
  },
  {
    files: ['src/core/**/*.ts'],
    rules: {
      'no-restricted-imports': [
        'error',
        {
          paths: ['react', 'react-native', 'expo-sqlite'],
          patterns: ['expo-*', 'react-native-*'],
        },
      ],
    },
  },
]);
