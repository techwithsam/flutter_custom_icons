import 'package:flutter/widgets.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Iconixto
  // ---------------------------------------------------------------------------
  group('Iconixto icons', () {
    test('icons have correct font family', () {
      expect(Iconixto.home.fontFamily, 'iconixto');
      expect(Iconixto.link.fontFamily, 'iconixto');
      expect(Iconixto.cog1.fontFamily, 'iconixto');
    });

    test('icons reference the correct package', () {
      expect(Iconixto.home.fontPackage, 'flutter_custom_icons');
    });

    test('icons have unique codepoints (sample)', () {
      final codepoints = <int>{
        Iconixto.home.codePoint,
        Iconixto.home2.codePoint,
        Iconixto.home3.codePoint,
        Iconixto.link.codePoint,
        Iconixto.cog1.codePoint,
      };
      expect(codepoints.length, 5);
    });

    test('icons are IconData instances', () {
      expect(Iconixto.home, isA<IconData>());
      expect(Iconixto.link, isA<IconData>());
      expect(Iconixto.zoomPlus, isA<IconData>());
    });
  });

  // ---------------------------------------------------------------------------
  // FeatherIcons
  // ---------------------------------------------------------------------------
  group('FeatherIcons icons', () {
    test('icons have correct font family', () {
      expect(FeatherIcons.activity.fontFamily, 'feathericons');
      expect(FeatherIcons.home.fontFamily, 'feathericons');
      expect(FeatherIcons.zoomIn.fontFamily, 'feathericons');
    });

    test('icons reference the correct package', () {
      expect(FeatherIcons.activity.fontPackage, 'flutter_custom_icons');
    });

    test('icons have unique codepoints (sample)', () {
      final codepoints = <int>{
        FeatherIcons.activity.codePoint,
        FeatherIcons.airplay.codePoint,
        FeatherIcons.alertCircle.codePoint,
        FeatherIcons.home.codePoint,
        FeatherIcons.zoomIn.codePoint,
      };
      expect(codepoints.length, 5);
    });

    test('icons are IconData instances', () {
      expect(FeatherIcons.activity, isA<IconData>());
      expect(FeatherIcons.home, isA<IconData>());
    });
  });

  // ---------------------------------------------------------------------------
  // FluentIcons
  // ---------------------------------------------------------------------------
  group('FluentIcons icons', () {
    test('icons have correct font family', () {
      expect(FluentIcons.add.fontFamily, 'fluenticons');
      expect(FluentIcons.activity.fontFamily, 'fluenticons');
    });

    test('icons reference the correct package', () {
      expect(FluentIcons.add.fontPackage, 'flutter_custom_icons');
    });

    test('icons have unique codepoints (sample)', () {
      final codepoints = <int>{
        FluentIcons.add.codePoint,
        FluentIcons.activity.codePoint,
        FluentIcons.support.codePoint,
        FluentIcons.full.codePoint,
        FluentIcons.square.codePoint,
      };
      expect(codepoints.length, 5);
    });

    test('icons are IconData instances', () {
      expect(FluentIcons.add, isA<IconData>());
      expect(FluentIcons.activity, isA<IconData>());
    });
  });
}
