# Flutter Custom Icons

|             Iconixto Icons            |             Feather Icons           |             Fluent Icons           |
| :----------------------------------: | :----------------------------------: | :----------------------------------: |
| <a title="Iconixto" href="https://github.com/techwithsam/flutter_custom_icons"><img src="https://raw.githubusercontent.com/techwithsam/flutter_custom_icons/main/screenshots/iconixto.png" width="100%"/></a> | <a title="Feather" href="https://github.com/techwithsam/flutter_custom_icons"><img src="https://raw.githubusercontent.com/techwithsam/flutter_custom_icons/main/screenshots/feather.png" width="100%"/></a> | <a title="Fluent" href="https://github.com/techwithsam/flutter_custom_icons"><img src="https://raw.githubusercontent.com/techwithsam/flutter_custom_icons/main/screenshots/fluent.png" width="100%"/></a> |

<p align="center">
  <b>Curated free icons • Lightweight font packs • Zero bloat • AI-agent ready</b>
</p>

<p align="center">
  <a href="#installation">Installation</a> •
  <a href="#usage">Usage</a> •
  <a href="#icon-families">Icon Families</a> •
  <a href="#adding-new-icons">Adding Icons</a> •
  <a href="#ai--mcp-integration">AI / MCP</a>
</p>

---

## ✨ Features

- 🎨 **5 050+ Icons** — Three curated icon families in one package
- ⚡ **Lightweight** — Bundled as `.ttf` fonts, minimal app size impact
- 🔥 **Easy to Use** — Simple API: `Icon(Iconixto.home)`, `Icon(FeatherIcons.activity)`, `Icon(FluentIcons.add)`
- 🎯 **Fully Themeable** — Customize color, size, and styling
- 🤖 **AI-Agent Ready** — MCP server + agent skill for AI-driven icon search and code generation
- 📦 **100% Free** — MIT licensed, ready for commercial use

## 📊 Icon Families

| Family | Dart Class | Count | Style | Usage |
|--------|-----------|-------|-------|-------|
| **Iconixto** | `Iconixto` | 1 704 | Modern, curated | `Icon(Iconixto.home)` |
| **Feather Icons** | `FeatherIcons` | 287 | Classic, minimal stroke | `Icon(FeatherIcons.activity)` |
| **Fluent Icons** | `FluentIcons` | 3 059 | Modern Microsoft-style | `Icon(FluentIcons.add)` |

## 📦 Installation

```yaml
dependencies:
  flutter_custom_icons: ^0.1.0
```

```bash
flutter pub get
```

## 🚀 Usage

```dart
import 'package:flutter_custom_icons/flutter_custom_icons.dart';

// Iconixto
Icon(Iconixto.home)
Icon(Iconixto.cog1, size: 20, color: Colors.blue)

// Feather Icons
Icon(FeatherIcons.activity)
Icon(FeatherIcons.home, size: 32)

// Fluent Icons
Icon(FluentIcons.add)
Icon(FluentIcons.settings, size: 24, color: Theme.of(context).colorScheme.primary)
```

## 📸 Examples

Check the [example app](example/) for a complete gallery of all available icons.

## 🛠️ Adding New Icons

1. Add SVG files to `assets/icons/`
2. Run the generation script (requires Node.js):

```bash
node tool/generate_icons.js
```

3. Regenerate the MCP registry:

```bash
python3 tool/generate_mcp_registry.py
```

4. Test in the example app

The script uses [Fantasticon](https://github.com/tancredi/fantasticon) to convert SVGs to a `.ttf` font and auto-generates the Dart class.

## 🤖 AI / MCP Integration

This package ships a **Model Context Protocol (MCP) server** that lets AI agents search, list, and look up all 5 050 icons without a Flutter environment, plus an **agent skill** with usage patterns and troubleshooting.

### MCP Tools

| Tool | Description |
|------|-------------|
| `list_families` | All families with icon counts |
| `search_icons` | Fuzzy name search across all families |
| `list_icons` | Paginated list for a specific family |
| `get_icon` | Full details + Flutter usage for one icon |
| `get_usage_snippet` | Ready-to-paste Flutter code snippet |

### Running the MCP server

```bash
cd mcp
dart pub get
dart run bin/server.dart
```

Or compile a fast binary:

```bash
dart compile exe mcp/bin/server.dart -o mcp/bin/flutter_icons_mcp
./mcp/bin/flutter_icons_mcp
```

### Registering with your AI agent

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

### Agent skill

The [`skill/SKILL.md`](skill/SKILL.md) file is a ready-to-install agent skill with the full API reference, common Flutter patterns, MCP integration guide, and troubleshooting tips.

## 📝 License

MIT License — See [LICENSE](LICENSE) for details.

Icons sourced from: [Heroicons](https://heroicons.com/), [Lucide](https://lucide.dev/), [Feather Icons](https://feathericons.com/)

## 🤝 Contributing

Contributions welcome! Fork, add your icons, and submit a PR.

## 💬 Support

Issues? Questions? [Open an issue](https://github.com/techwithsam/flutter_custom_icons/issues)

---

<div align="center">

Made with ❤️ for the Flutter community

</div>
