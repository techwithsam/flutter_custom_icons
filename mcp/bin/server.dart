#!/usr/bin/env dart
// ignore_for_file: avoid_print

/// flutter_custom_icons MCP Server
///
/// A Model Context Protocol (MCP) server over stdio that lets AI agents
/// search, list, and look up icons from the flutter_custom_icons package.
///
/// Usage:
///   dart run mcp/bin/server.dart
///
/// Or compile once and run the binary:
///   dart compile exe mcp/bin/server.dart -o mcp/bin/flutter_icons_mcp
///   ./mcp/bin/flutter_icons_mcp
///
/// MCP tools exposed:
///   - list_families        → list all icon families with counts
///   - list_icons           → paginated list of icons in a family
///   - search_icons         → fuzzy-search icons by name across all families
///   - get_icon             → get codepoint + usage snippet for one icon
///   - get_usage_snippet    → return a Flutter code snippet for an icon

import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_icons_mcp/icon_registry.dart';

void main() {
  final server = McpServer();
  server.run();
}

// ---------------------------------------------------------------------------
// MCP server (JSON-RPC 2.0 over stdio)
// ---------------------------------------------------------------------------

class McpServer {
  final registry = IconRegistry();

  void run() {
    stderr.writeln('[flutter_custom_icons MCP] Server started');

    stdin.transform(utf8.decoder).transform(const LineSplitter()).listen(
      (line) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) return;
        try {
          final request = jsonDecode(trimmed) as Map<String, dynamic>;
          final response = _handle(request);
          stdout.writeln(jsonEncode(response));
        } catch (e) {
          stdout.writeln(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': null,
              'error': {'code': -32700, 'message': 'Parse error: $e'},
            }),
          );
        }
      },
      onError: (Object e) => stderr.writeln('[MCP] stdin error: $e'),
      onDone: () => stderr.writeln('[MCP] stdin closed'),
    );
  }

  Map<String, dynamic> _handle(Map<String, dynamic> req) {
    final id = req['id'];
    final method = req['method'] as String? ?? '';
    final params = (req['params'] as Map<String, dynamic>?) ?? {};

    try {
      final result = switch (method) {
        'initialize' => _initialize(params),
        'tools/list' => _toolsList(),
        'tools/call' => _toolsCall(params),
        _ => throw McpError(-32601, 'Method not found: $method'),
      };
      return {'jsonrpc': '2.0', 'id': id, 'result': result};
    } on McpError catch (e) {
      return {
        'jsonrpc': '2.0',
        'id': id,
        'error': {'code': e.code, 'message': e.message},
      };
    } catch (e) {
      return {
        'jsonrpc': '2.0',
        'id': id,
        'error': {'code': -32603, 'message': 'Internal error: $e'},
      };
    }
  }

  Map<String, dynamic> _initialize(Map<String, dynamic> params) => {
    'protocolVersion': '2024-11-05',
    'serverInfo': {
      'name': 'flutter_custom_icons',
      'version': '1.0.0',
    },
    'capabilities': {'tools': {}},
  };

  Map<String, dynamic> _toolsList() => {
    'tools': [
      {
        'name': 'list_families',
        'description':
            'List all icon families available in flutter_custom_icons with icon counts.',
        'inputSchema': {
          'type': 'object',
          'properties': {},
        },
      },
      {
        'name': 'list_icons',
        'description':
            'List icons in a specific family. Returns names, codepoints, and usage. '
            'Use `cursor` from the previous response to paginate.',
        'inputSchema': {
          'type': 'object',
          'properties': {
            'family': {
              'type': 'string',
              'enum': ['feather', 'fluent', 'iconixto'],
              'description': 'Icon family to list.',
            },
            'limit': {
              'type': 'integer',
              'description': 'Max results to return (default 50, max 200).',
            },
            'cursor': {
              'type': 'integer',
              'description': 'Start offset for pagination (default 0).',
            },
          },
          'required': ['family'],
        },
      },
      {
        'name': 'search_icons',
        'description':
            'Search for icons by name across all families (or a specific one). '
            'Returns up to `limit` matches sorted by relevance.',
        'inputSchema': {
          'type': 'object',
          'properties': {
            'query': {
              'type': 'string',
              'description': 'Search term (case-insensitive substring match).',
            },
            'family': {
              'type': 'string',
              'enum': ['feather', 'fluent', 'iconixto', 'all'],
              'description': 'Restrict search to a family (default "all").',
            },
            'limit': {
              'type': 'integer',
              'description': 'Max results (default 20, max 100).',
            },
          },
          'required': ['query'],
        },
      },
      {
        'name': 'get_icon',
        'description':
            'Get full details for a specific icon: codepoint, family, and Flutter usage snippet.',
        'inputSchema': {
          'type': 'object',
          'properties': {
            'family': {
              'type': 'string',
              'enum': ['feather', 'fluent', 'iconixto'],
              'description': 'Icon family.',
            },
            'name': {
              'type': 'string',
              'description': 'Exact icon name (Dart identifier, e.g. "home").',
            },
          },
          'required': ['family', 'name'],
        },
      },
      {
        'name': 'get_usage_snippet',
        'description':
            'Return a ready-to-paste Flutter code snippet for an icon, '
            'including the import statement.',
        'inputSchema': {
          'type': 'object',
          'properties': {
            'family': {
              'type': 'string',
              'enum': ['feather', 'fluent', 'iconixto'],
            },
            'name': {'type': 'string'},
            'size': {
              'type': 'number',
              'description': 'Optional icon size (default 24).',
            },
            'color': {
              'type': 'string',
              'description':
                  'Optional color as a Flutter color expression, e.g. "Colors.blue".',
            },
          },
          'required': ['family', 'name'],
        },
      },
    ],
  };

  Map<String, dynamic> _toolsCall(Map<String, dynamic> params) {
    final name = params['name'] as String? ?? '';
    final args = (params['arguments'] as Map<String, dynamic>?) ?? {};

    final text = switch (name) {
      'list_families' => _listFamilies(),
      'list_icons' => _listIcons(args),
      'search_icons' => _searchIcons(args),
      'get_icon' => _getIcon(args),
      'get_usage_snippet' => _getUsageSnippet(args),
      _ => throw McpError(-32601, 'Unknown tool: $name'),
    };

    return {
      'content': [
        {'type': 'text', 'text': text},
      ],
    };
  }

  // ---- Tool implementations ------------------------------------------------

  String _listFamilies() {
    final families = registry.families;
    final sb = StringBuffer('Icon families in flutter_custom_icons:\n\n');
    for (final f in families) {
      sb.writeln('• **${f.displayName}** (`${f.id}`)');
      sb.writeln('  Class: `${f.dartClass}`');
      sb.writeln('  Icons: ${f.icons.length}');
      sb.writeln('  Usage: `Icon(${f.dartClass}.iconName)`');
      sb.writeln();
    }
    sb.writeln('Import: `import \'package:flutter_custom_icons/flutter_custom_icons.dart\';`');
    return sb.toString();
  }

  String _listIcons(Map<String, dynamic> args) {
    final familyId = args['family'] as String? ?? '';
    final limit = ((args['limit'] as num?)?.toInt() ?? 50).clamp(1, 200);
    final cursor = ((args['cursor'] as num?)?.toInt() ?? 0).clamp(0, 999999);

    final family = registry.family(familyId);
    if (family == null) {
      throw McpError(-32602, 'Unknown family: $familyId. Use feather, fluent, or iconixto.');
    }

    final icons = family.icons;
    final slice = icons.skip(cursor).take(limit).toList();
    final nextCursor = cursor + slice.length;
    final hasMore = nextCursor < icons.length;

    final sb = StringBuffer(
      '**${family.displayName}** icons (${cursor + 1}–$nextCursor of ${icons.length}):\n\n',
    );
    for (final icon in slice) {
      sb.writeln('- `${icon.name}` → `Icon(${family.dartClass}.${icon.name})`  (U+${icon.codepoint.toRadixString(16).toUpperCase().padLeft(4, '0')})');
    }
    if (hasMore) {
      sb.writeln('\n_${icons.length - nextCursor} more. Pass `cursor: $nextCursor` for next page._');
    }
    return sb.toString();
  }

  String _searchIcons(Map<String, dynamic> args) {
    final query = (args['query'] as String? ?? '').toLowerCase().trim();
    final familyFilter = args['family'] as String? ?? 'all';
    final limit = ((args['limit'] as num?)?.toInt() ?? 20).clamp(1, 100);

    if (query.isEmpty) throw McpError(-32602, '`query` must not be empty.');

    final results = <_SearchResult>[];
    for (final family in registry.families) {
      if (familyFilter != 'all' && family.id != familyFilter) continue;
      for (final icon in family.icons) {
        if (icon.name.toLowerCase().contains(query)) {
          results.add(_SearchResult(family: family, icon: icon));
        }
      }
    }

    // Exact prefix matches first
    results.sort((a, b) {
      final aExact = a.icon.name.toLowerCase().startsWith(query) ? 0 : 1;
      final bExact = b.icon.name.toLowerCase().startsWith(query) ? 0 : 1;
      if (aExact != bExact) return aExact - bExact;
      return a.icon.name.compareTo(b.icon.name);
    });

    final top = results.take(limit).toList();
    if (top.isEmpty) return 'No icons matching "$query" found.';

    final sb = StringBuffer('Found ${results.length} icon(s) matching "$query"');
    if (results.length > limit) sb.write(' (showing top $limit)');
    sb.writeln(':\n');
    for (final r in top) {
      sb.writeln('- **${r.family.displayName}** · `${r.icon.name}` → `Icon(${r.family.dartClass}.${r.icon.name})`');
    }
    return sb.toString();
  }

  String _getIcon(Map<String, dynamic> args) {
    final familyId = args['family'] as String? ?? '';
    final iconName = args['name'] as String? ?? '';

    final family = registry.family(familyId);
    if (family == null) throw McpError(-32602, 'Unknown family: $familyId');

    final icon = family.icon(iconName);
    if (icon == null) throw McpError(-32602, 'Icon "$iconName" not found in $familyId.');

    return '''
**${family.displayName} · `${icon.name}`**

| Property | Value |
|---|---|
| Family | `${family.id}` |
| Dart class | `${family.dartClass}` |
| Codepoint | U+${icon.codepoint.toRadixString(16).toUpperCase().padLeft(4, '0')} |
| Font family | `${family.fontFamily}` |

**Flutter usage:**
```dart
import 'package:flutter_custom_icons/flutter_custom_icons.dart';

Icon(${family.dartClass}.${icon.name})
Icon(${family.dartClass}.${icon.name}, size: 32, color: Colors.blue)
''';
  }

  String _getUsageSnippet(Map<String, dynamic> args) {
    final familyId = args['family'] as String? ?? '';
    final iconName = args['name'] as String? ?? '';
    final size = (args['size'] as num?)?.toDouble();
    final color = args['color'] as String?;

    final family = registry.family(familyId);
    if (family == null) throw McpError(-32602, 'Unknown family: $familyId');

    final icon = family.icon(iconName);
    if (icon == null) throw McpError(-32602, 'Icon "$iconName" not found in $familyId.');

    final sizeStr = size != null ? ', size: $size' : '';
    final colorStr = color != null ? ', color: $color' : '';

    return '''
```dart
import 'package:flutter_custom_icons/flutter_custom_icons.dart';

// Minimal
Icon(${family.dartClass}.${icon.name})

// With options
Icon(
  ${family.dartClass}.${icon.name}$sizeStr$colorStr,
)
```
''';
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

class McpError implements Exception {
  McpError(this.code, this.message);
  final int code;
  final String message;
}

class _SearchResult {
  _SearchResult({required this.family, required this.icon});
  final IconFamily family;
  final IconEntry icon;
}
