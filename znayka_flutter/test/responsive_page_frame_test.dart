import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/core/widgets/responsive_page_frame.dart';

void main() {
  testWidgets('wide pages are centered and constrained for readability',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ResponsivePageFrame(
          maxWidth: 860,
          child: ColoredBox(
            key: ValueKey('responsive-content'),
            color: Colors.white,
          ),
        ),
      ),
    ));

    final rect =
        tester.getRect(find.byKey(const ValueKey('responsive-content')));
    expect(rect.width, 860);
    expect(rect.height, 800);
    expect(rect.center.dx, 640);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone pages use the full available width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ResponsivePageFrame(
          maxWidth: 860,
          child: ColoredBox(
            key: ValueKey('responsive-content'),
            color: Colors.white,
          ),
        ),
      ),
    ));

    expect(
      tester.getSize(find.byKey(const ValueKey('responsive-content'))).width,
      390,
    );
    expect(tester.takeException(), isNull);
  });
}
