import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/main.dart';
import 'package:flutterapp/service/authservice.dart';
import 'package:integration_test/integration_test.dart';

import 'firebase_emulator_setup.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await FirebaseEmulatorSetup.initialize();
    await FirebaseEmulatorSetup.ensureGuestUser();
  });

  setUp(() async {
    // Reset auth state and Firestore posts/users between tests so nothing leaks.
    await AuthService().signOut();
    await FirebaseEmulatorSetup.clearCollection('posts');
    await FirebaseEmulatorSetup.clearCollection('users');
  });

  group('post-flow end-to-end tests', () {
    testWidgets('Home page loads cleanly with Auth and Firestore emulators', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      expect(find.byKey(Appkeys.homePage), findsOneWidget);
    });
  });
}
