---
name: flutter-custom-icons
description: >
  Use icons from the flutter_custom_icons package (Feather Icons, Fluent Icons,
  Iconixto) in Flutter apps. Use this skill when writing or reviewing Flutter UI
  code that needs icons, when searching for the right icon name, or when
  explaining how to use the package. Also covers running the MCP server and
  the icon-generation workflow.
---

# flutter_custom_icons Skill

## Package Overview

`flutter_custom_icons` bundles **three curated icon families** as lightweight
`.ttf` fonts. There is no SVG rendering at runtime — icons are rendered by
Flutter's `Icon` widget just like `Icons.home` from Material.

| Family | Dart Class | Count | Style |
|--------|-----------|-------|-------|
| Feather Icons | `FeatherIcons` | 287 | Minimal, stroke-based |
| Fluent Icons | `FluentIcons` | 3 059 | Modern Microsoft-style |
| Iconixto | `Iconixto` | 1 704 | Curated modern set |

---

## Installation

```yaml
# pubspec.yaml
dependencies:
  flutter_custom_icons: ^0.0.4
```

```bash
flutter pub get
```

---

## Import

Always use the single barrel import:

```dart
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
```

---

## Basic Usage

```dart
import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';

// Feather Icons
Icon(FeatherIcons.activity)
Icon(FeatherIcons.home, size: 32, color: Colors.blue)

// Fluent Icons
Icon(FluentIcons.add)
Icon(FluentIcons.activity, size: 24)

// Iconixto
Icon(Iconixto.home)
Icon(Iconixto.cog1, size: 20, color: Theme.of(context).colorScheme.primary)
```

---

## Finding the Right Icon

### Via MCP Server (preferred for agents)

If the MCP server is running (see §MCP Server below), use these tools:

| Tool | Purpose |
|------|---------|
| `list_families` | Show all families with counts |
| `search_icons` | Fuzzy search by name across all families |
| `list_icons` | Paginated list of a specific family |
| `get_icon` | Full details + usage for a specific icon |
| `get_usage_snippet` | Ready-to-paste Flutter code snippet |

**Example flow for an agent:**
1. Call `search_icons(query: "home")` to find candidate icons
2. Call `get_usage_snippet(family: "feather", name: "home")` to get the snippet
3. Paste into the Flutter file

### Manual lookup

Browse the class statically by prefix — all icon names are `static const IconData`:

```dart
// All Feather Icons:
FeatherIcons.activity    FeatherIcons.airplay    FeatherIcons.alertCircle
FeatherIcons.home        FeatherIcons.search     FeatherIcons.settings

// All Fluent Icons:
FluentIcons.add          FluentIcons.activity    FluentIcons.support
FluentIcons.home         FluentIcons.search      FluentIcons.settings

// All Iconixto:
Iconixto.home            Iconixto.home2          Iconixto.cog1
Iconixto.link            Iconixto.zoomPlus       Iconixto.writeAI
```

---

## Common Patterns

### Icon with label (bottom nav)
```dart
NavigationDestination(
  icon: Icon(FeatherIcons.home),
  label: 'Home',
)
```

### Icon button
```dart
IconButton(
  icon: Icon(FluentIcons.add, size: 20),
  onPressed: () {},
)
```

### Themed icon
```dart
Icon(
  Iconixto.cog1,
  color: Theme.of(context).colorScheme.primary,
  size: 28,
)
```

### In a ListTile
```dart
ListTile(
  leading: Icon(FeatherIcons.activity),
  title: Text('Activity'),
)
```

---

## Dart API Quick Reference

All three classes follow the same pattern:

```dart
// Every icon is a static const IconData
static const IconData <name> = IconData(
  <codepoint>,
  fontFamily: '<family>',
  fontPackage: 'flutter_custom_icons',
);
```

`IconData` properties available at runtime:
- `.codePoint` — Unicode codepoint (int)
- `.fontFamily` — font family name string
- `.fontPackage` — always `'flutter_custom_icons'`

---

## Adding New Icons (Iconixto family only)

1. Drop SVG files into `assets/icons/`
2. Run the generator (requires Node.js + npx):

```bash
node tool/generate_icons.js
```

This uses [Fantasticon](https://github.com/tancredi/fantasticon) to compile
SVGs → `.ttf` and auto-generates `lib/src/iconixto_icons.dart`.

After generating, **also regenerate the MCP registry**:

```bash
python3 tool/generate_mcp_registry.py
```

---

## MCP Server

The MCP server (`mcp/`) is a pure-Dart stdio JSON-RPC 2.0 server that exposes
the icon registry to AI agents **without** requiring a Flutter environment.

### Running the server

```bash
cd mcp
dart pub get
dart run bin/server.dart
```

### Compiling a binary (faster cold start)

```bash
cd mcp
dart compile exe bin/server.dart -o bin/flutter_icons_mcp
./bin/flutter_icons_mcp
```

### Registering with an agent

Add to your MCP config (e.g. `.gemini/settings.json`):

```json
{
  "mcpServers": {
    "flutter-custom-icons": {
      "command": "dart",
      "args": ["run", "/path/to/flutter_custom_icons/mcp/bin/server.dart"]
    }
  }
}
```

Or with the compiled binary:

```json
{
  "mcpServers": {
    "flutter-custom-icons": {
      "command": "/path/to/flutter_custom_icons/mcp/bin/flutter_icons_mcp"
    }
  }
}
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Icon shows as a box / missing | Check the icon name is spelled correctly (case-sensitive Dart identifier) |
| `fontPackage` wrong | Don't copy `IconData` manually — always use the class (e.g. `FeatherIcons.home`) |
| New icons not showing after generation | Run `flutter pub get` after regenerating |
| MCP server: `Icon not found` | Icon name must be the exact Dart identifier, not the SVG filename |

---

## Package Structure

```
flutter_custom_icons/
├── lib/
│   ├── flutter_custom_icons.dart   ← barrel export (import this)
│   └── src/
│       ├── feather_icons.dart       ← FeatherIcons class (287 icons)
│       ├── fluent_icons.dart        ← FluentIcons class (3 059 icons)
│       └── iconixto_icons.dart      ← Iconixto class (1 704 icons)
├── assets/
│   ├── fonts/                       ← TTF font files
│   └── icons/                       ← source SVGs (for Iconixto)
├── mcp/
│   ├── bin/server.dart              ← MCP stdio server entry point
│   ├── lib/icon_registry.dart       ← AUTO-GENERATED icon data (pure Dart)
│   └── pubspec.yaml
├── tool/
│   ├── generate_icons.js            ← SVG → TTF + Dart (Node.js)
│   └── generate_mcp_registry.py    ← Dart sources → MCP registry
└── test/
    └── flutter_custom_icons_test.dart
```
