const { getDefaultConfig } = require("expo/metro-config");

const config = getDefaultConfig(__dirname);

// Prefer the CommonJS `main` field before `module` so Metro resolves packages
// to their CommonJS build when ESM fields cause resolution issues.
config.resolver.resolverMainFields = [
  "react-native",
  "main",
  "module",
  "browser",
];

module.exports = config;
