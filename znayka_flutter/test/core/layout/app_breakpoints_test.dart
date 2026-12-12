import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/core/layout/app_breakpoints.dart';

void main() {
  group('AppBreakpoints subject layout', () {
    test('uses two compact columns on common phone widths', () {
      expect(AppBreakpoints.subjectColumns(393), 2);
      expect(AppBreakpoints.subjectColumns(360), 2);
    });

    test('keeps a single column on very narrow phones', () {
      expect(AppBreakpoints.subjectColumns(359), 1);
    });

    test('uses the wide portrait card ratio on phones', () {
      expect(
        AppBreakpoints.subjectCardAspectRatio(2, compact: true),
        2.28,
      );
    });

    test('preserves tablet and desktop column counts', () {
      expect(AppBreakpoints.subjectColumns(768), 3);
      expect(AppBreakpoints.subjectColumns(1200), 5);
    });
  });
}
