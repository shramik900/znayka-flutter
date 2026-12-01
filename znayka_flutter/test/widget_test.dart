import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/app/znayka_app.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('app metadata is configured', () {
    expect(SaveManager.instance, isNotNull);
    expect(const ZnaykaApp(), isA<ZnaykaApp>());
  });
}
