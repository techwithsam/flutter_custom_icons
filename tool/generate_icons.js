// Automation script for generating icon font and Dart class
// Usage: node tool/generate_icons.js
//
// Requires: npm install -g fantasticon  (or uses npx)
// Generates:
//   - assets/fonts/iconixto.ttf
//   - lib/src/iconixto_icons.dart      (typed IconData consts)
// After running this, also run:
//   python3 tool/generate_mcp_registry.py

const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const ICONS_DIR = path.resolve(__dirname, '../assets/icons');
const FONTS_DIR = path.resolve(__dirname, '../assets/fonts');
const FONT_NAME = 'iconixto';
const OUTPUT_JSON = path.join(FONTS_DIR, `${FONT_NAME}.json`);
const OUTPUT_TTF = path.join(FONTS_DIR, `${FONT_NAME}.ttf`);
const DART_CLASS_PATH = path.resolve(__dirname, '../lib/src/iconixto_icons.dart');

// 1. Run Fantasticon to generate font and mapping
console.log('Generating font and mapping with Fantasticon...');
execSync(
  `npx fantasticon ${ICONS_DIR} --output ${FONTS_DIR} --name ${FONT_NAME} --font-types ttf --asset-types json`,
  { stdio: 'inherit' }
);

// 2. Read mapping and generate Dart class
console.log('Generating Dart icon class...');
const mapping = JSON.parse(fs.readFileSync(OUTPUT_JSON, 'utf8'));

// Convert a kebab/underscore/space name to lowerCamelCase suitable for Dart identifiers
function toCamelCase(name) {
  return name
    .replace(/[^a-zA-Z0-9_\- ]/g, '') // strip non-identifier chars
    .replace(/[\- _]+(.)/g, (_, chr) => chr.toUpperCase())
    .replace(/^(\d)/, '_$1'); // prefix leading digits with underscore
}

const dartHeader = `import 'package:flutter/widgets.dart';

/// Iconixto Icons Icon Set
///
/// A curated set of modern icons.
/// Usage: \`Icon(Iconixto.home)\`
class Iconixto {
  Iconixto._();

`;

let dartIcons = '';
for (const [iconName, codepoint] of Object.entries(mapping)) {
  const dartName = toCamelCase(iconName);
  const hex = Number(codepoint).toString(16);
  dartIcons +=
    `  static const IconData ${dartName} = IconData(\n` +
    `    0x${hex},\n` +
    `    fontFamily: '${FONT_NAME}',\n` +
    `    fontPackage: 'flutter_custom_icons',\n` +
    `  );\n`;
}

const dartFooter = '}\n';

fs.writeFileSync(DART_CLASS_PATH, dartHeader + dartIcons + dartFooter, 'utf8');
console.log('Done!');
console.log(`\nFont file:  ${OUTPUT_TTF}`);
console.log(`Dart class: ${DART_CLASS_PATH}`);
console.log('\nNext: run  python3 tool/generate_mcp_registry.py  to update the MCP registry.');
