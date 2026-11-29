# Changelog

## 0.1.1

* Updated README with correct icon counts (5 050 total), v0.1.0 install version,
  and a full AI / MCP Integration section covering the MCP server tools,
  run instructions, agent config, and agent skill link.

## 0.1.0

* **MCP Server** — added `mcp/` directory: a pure-Dart stdio JSON-RPC 2.0 server
  (`mcp/bin/server.dart`) that lets AI agents search, list, and look up all 5 050 icons
  without a Flutter environment. Tools: `list_families`, `list_icons`, `search_icons`,
  `get_icon`, `get_usage_snippet`.
* **AI Agent Skill** — added `skill/SKILL.md` with full usage guide, MCP integration
  instructions, common patterns, and troubleshooting for agent-driven workflows.
* **Dart fixes** — added explicit `IconData` type annotations to all 3 059 `FluentIcons`
  and 1 704 `Iconixto` constants (were previously untyped `static const`).
* **Library named** — `flutter_custom_icons.dart` now declares `library flutter_custom_icons`
  with full doc comments for all three families.
* **Flutter SDK constraint** — bumped minimum Flutter from `>=1.17.0` to `>=3.24.0`
  (Dart SDK `>=3.5.0`) to match current stable toolchain.
* **Generator updated** — `tool/generate_icons.js` now emits fully-typed `IconData`
  declarations and hints to run `generate_mcp_registry.py` afterward.
* **New tool** — `tool/generate_mcp_registry.py` auto-generates `mcp/lib/icon_registry.dart`
  from the Dart source files.
* **Tests expanded** — test suite now covers all three icon families (font family,
  package name, codepoint uniqueness, and type assertions).

## 0.0.4

* Update README.md

## 0.0.3

* Bug fix for FeatherIcons
* Added Fluent Icon family to the package

## 0.0.2

* Enhanced documentation with comprehensive updates
* Added Icon Gallery section showcasing sample icons from both families
* Updated all documentation to reflect dual icon family API (Iconixto + FeatherIcons)
* Corrected file paths and class names in QUICKSTART guide
* Improved README with visual icon previews and better usage examples
* Fixed markdown formatting issues for better readability
* Added white color styling to icon previews for better visibility

## 0.0.1

* Initial release of Flutter Custom Icons
* Added curated free icons in the Iconixto set (sample):
  * `Iconixto.home`, `Iconixto.home2`, `Iconixto.home3`, `Iconixto.home4`
  * `Iconixto.link`, `Iconixto.link1`, `Iconixto.link2`, `Iconixto.link3`
  * `Iconixto.cog1`, `Iconixto.cog2`
  * `Iconixto.zoomPlus`
* Automation script (`tool/generate_icons.js`) for easy icon generation
* Complete documentation and examples
* Test suite to verify icon integrity
* MIT License

### Features

* Lightweight `.ttf` font format
* Easy-to-use Flutter APIs: `Icon(Iconixto.iconName)` and `Icon(FeatherIcons.name)`
* Scalable and themeable icons
* Automated workflow for adding new icons
