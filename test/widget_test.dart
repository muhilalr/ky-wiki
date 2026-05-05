import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ky_wiki_new/core/constants/app_strings.dart';
import 'package:ky_wiki_new/data/services/local_storage_service.dart';
import 'package:ky_wiki_new/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app shows login screen for signed-out user', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.instance.init();

    await tester.pumpWidget(const KyWikiApp());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.loginTitle), findsOneWidget);
    expect(find.text(AppStrings.loginButton), findsOneWidget);
  });
}
