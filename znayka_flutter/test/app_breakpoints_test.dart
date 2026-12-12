import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/core/layout/app_breakpoints.dart';

void main() {
  group('AppBreakpoints', () {
    test('selects one, two, three and five subject columns', () {
      expect(AppBreakpoints.subjectColumns(375), 1);
      expect(AppBreakpoints.subjectColumns(600), 2);
      expect(AppBreakpoints.subjectColumns(900), 3);
      expect(AppBreakpoints.subjectColumns(1280), 5);
    });

    test('caps content width on ultra-wide displays', () {
      expect(AppBreakpoints.contentWidth(2400), 1600);
      expect(AppBreakpoints.contentWidth(900), 900);
    });
  });
}
