import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sublingo/vault.dart';
import 'package:sublingo/live.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('remember, restart, forget and delete last entry', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final a = KeyVault();
    await a.restore();
    expect(a.saved, isEmpty);
    await a.persist('one', true);
    await a.persist('two', true);
    final b = KeyVault();
    await b.restore();
    expect(b.saved, {'one', 'two'});
    await b.persist('one', false);
    await a.restore();
    expect(a.saved, {'two'});
    await b.persist('two', false);
    await a.restore();
    expect(a.saved, isEmpty);
  });
  test('live Persian setup and bounded captions', () {
    final data = setup('fa')['setup'];
    expect(
      data['generationConfig']['translationConfig']['targetLanguageCode'],
      'fa',
    );
    expect(appendCaption('a' * 4000, 'b').length, 4000);
  });
}
