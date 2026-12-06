import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/constants/textconstants.dart';
import 'package:flutterapp/main.dart';
import 'package:flutterapp/service/authservice.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:integration_test/integration_test.dart';

import '../firebase_emulator_setup.dart';
import '../util.dart';
import 'auth_flow_util.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await FirebaseEmulatorSetup.initialize();
    await FirebaseEmulatorSetup.ensureGuestUser();
    await FirebaseEmulatorSetup.seedInitialPost();
  });

  setUp(() async {
    // AuthService.signOut also resets the static Authorized flags, so a failed
    // test cannot leak its (guest/authenticated) state into the next one.
    await AuthService().signOut();
    await FirebaseEmulatorSetup.clearCollection('users');
  });

  group('end-to-end test', () {
    testWidgets(
      'Unauthenticated User enters the app and switches to settings page and back',
      (tester) async {
        await tester.pumpWidget(const MyApp());
        expect(find.byKey(Appkeys.homePage), findsOneWidget);
        expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);
        await toSettingsPage(tester);

        final settingsPage = find.byKey(Appkeys.settingsPage);

        expect(settingsPage, findsOneWidget);
        expect(
          find.descendant(
            of: settingsPage,
            matching: find.text(Textconstants.usernamePlaceholder),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: settingsPage,
            matching: find.text(Textconstants.displaynamePlaceholder),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: settingsPage,
            matching: find.text(Textconstants.emailPlaceholder),
          ),
          findsOneWidget,
        );
        final homeButton = find.byKey(Appkeys.homebutton);
        await tester.ensureVisible(homeButton);
        await tester.pump();
        await tester.tap(homeButton);
        await tester.pumpAndSettle();
        expect(find.byKey(Appkeys.homePage), findsOneWidget);
        expect(find.byKey(Appkeys.settingsPage), findsNothing);
      },
    );

    testWidgets("Unauthenticated User Sign's Up and Logs out", (tester) async {
      final String username = "JohnDoe";
      final String email =
          "john.${DateTime.now().millisecondsSinceEpoch}@example.com";
      final String password = "secret1234!";

      await tester.pumpWidget(const MyApp());
      expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);

      await tester.tap(find.byKey(Appkeys.openSignUpModalButton));
      await tester.pumpAndSettle();

      await fillAndSubmitSignUp(
        tester,
        username: username,
        email: email,
        password: password,
      );

      expect(find.byKey(Appkeys.unauthenticatedFooter), findsNothing);

      await toSettingsPage(tester);

      expect(find.byKey(Appkeys.settingsPage), findsOneWidget);
      expect(settingsFieldText(tester, Appkeys.displayName), username);
      expect(settingsFieldText(tester, Appkeys.email), email);

      await logOut(tester);
    });

    testWidgets('User signs up, logs out, logs in again and logs out', (
      tester,
    ) async {
      final String username = 'JaneDoe';
      final String email =
          'jane.${DateTime.now().millisecondsSinceEpoch}@example.com';
      final String password = 'secret1234!';

      await tester.pumpWidget(const MyApp());
      expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);

      await tester.tap(find.byKey(Appkeys.openSignUpModalButton));
      await tester.pumpAndSettle();
      await fillAndSubmitSignUp(
        tester,
        username: username,
        email: email,
        password: password,
      );

      expect(find.byKey(Appkeys.unauthenticatedFooter), findsNothing);

      await logOut(tester);

      await tester.tap(find.byKey(Appkeys.openLoginModalButton));
      await tester.pumpAndSettle();
      await fillAndSubmitLogin(tester, email: email, password: password);

      expect(find.byKey(Appkeys.loginModal), findsNothing);
      expect(find.byKey(Appkeys.unauthenticatedFooter), findsNothing);

      await toSettingsPage(tester);
      expect(find.byKey(Appkeys.settingsPage), findsOneWidget);
      expect(settingsFieldText(tester, Appkeys.displayName), username);
      expect(settingsFieldText(tester, Appkeys.email), email);

      await logOut(tester);
    });

    testWidgets('Password visibility can be toggled in the login modal', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.byKey(Appkeys.openLoginModalButton));
      await tester.pumpAndSettle();
      expect(find.byKey(Appkeys.loginModal), findsOneWidget);

      await tester.enterText(
        find.byKey(Appkeys.passwordTextField),
        'secret1234!',
      );
      await tester.pump();

      expect(isObscured(tester), isTrue);

      await tester.tap(find.byKey(Appkeys.togglePasswordVisibilityButton));
      await tester.pump();
      expect(isObscured(tester), isFalse);

      await tester.tap(find.byKey(Appkeys.togglePasswordVisibilityButton));
      await tester.pump();
      expect(isObscured(tester), isTrue);
    });

    testWidgets(
      'Comment button: unauthenticated users receive sign-up-or-login modal, '
      'authenticated users receive comment modal',
      (tester) async {
        final String username = 'CarlDoe';
        final String email =
            'carl.${DateTime.now().millisecondsSinceEpoch}@example.com';
        final String password = 'secret1234!';

        await tester.pumpWidget(const MyApp());
        expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);

        await waitForAndTapFirst(
          tester,
          Appkeys.commentButton,
          reason:
              'posts to load before tapping comment button (unauthenticated)',
        );
        expect(find.byKey(Appkeys.signUpOrLoginModal), findsOneWidget);
        expect(find.byKey(Appkeys.commentModal), findsNothing);

        await tester.tap(find.byKey(Appkeys.signUpModalButtonsignupOrlogin));
        await tester.pumpAndSettle();
        expect(find.byKey(Appkeys.signUpOrLoginModal), findsNothing);
        expect(find.byKey(Appkeys.signUpModal), findsOneWidget);

        await fillAndSubmitSignUp(
          tester,
          username: username,
          email: email,
          password: password,
        );
        expect(find.byKey(Appkeys.signUpModal), findsNothing);
        expect(find.byKey(Appkeys.unauthenticatedFooter), findsNothing);

        await waitForAndTapFirst(
          tester,
          Appkeys.commentButton,
          reason: 'posts to load before tapping comment button (authenticated)',
        );
        expect(find.byKey(Appkeys.commentModal), findsOneWidget);
        expect(find.byKey(Appkeys.signUpOrLoginModal), findsNothing);

        Navigator.of(tester.element(find.byKey(Appkeys.commentModal))).pop();
        await tester.pumpAndSettle();
        expect(find.byKey(Appkeys.commentModal), findsNothing);

        await logOut(tester);
      },
    );
  });

  testWidgets('User switches between login and sign-up modal', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(Appkeys.openLoginModalButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Appkeys.loginModal), findsOneWidget);
    expect(find.byKey(Appkeys.signUpModal), findsNothing);

    await tester.tap(find.byKey(Appkeys.switchToSignUpButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Appkeys.signUpModal), findsOneWidget);
    expect(find.byKey(Appkeys.loginModal), findsNothing);

    await tester.tap(find.byKey(Appkeys.switchToLoginButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Appkeys.loginModal), findsOneWidget);
    expect(find.byKey(Appkeys.signUpModal), findsNothing);

    await tester.tap(find.byKey(Appkeys.switchToSignUpButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Appkeys.signUpModal), findsOneWidget);

    await tester.tap(find.byKey(Appkeys.switchToLoginButton));
    await tester.pumpAndSettle();
    expect(find.byKey(Appkeys.loginModal), findsOneWidget);

    expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);
  });

  testWidgets(
    'Guest user cannot comment or like and sees a restriction modal',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);

      await tester.tap(find.byKey(Appkeys.loginAsGuestButton));
      await pumpUntil(
        tester,
        () =>
            find.byKey(Appkeys.unauthenticatedFooter).evaluate().isEmpty &&
            Authorized.isGuest,
        reason:
            'guest login to finish (footer authenticated and guest flag set)',
      );
      expect(find.byKey(Appkeys.unauthenticatedFooter), findsNothing);
      expect(find.byKey(Appkeys.homePage), findsOneWidget);

      await waitForAndTapFirst(
        tester,
        Appkeys.commentButton,
        reason: 'posts to load before tapping comment button as guest',
      );
      expect(find.byKey(Appkeys.guestRestrictionModal), findsOneWidget);
      expect(find.byKey(Appkeys.commentModal), findsNothing);
      expect(find.byKey(Appkeys.signUpOrLoginModal), findsNothing);

      Navigator.of(
        tester.element(find.byKey(Appkeys.guestRestrictionModal)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byKey(Appkeys.guestRestrictionModal), findsNothing);

      await waitForAndTapFirst(
        tester,
        Appkeys.likeButton,
        reason: 'posts to load before tapping like button as guest',
      );
      expect(find.byKey(Appkeys.guestRestrictionModal), findsOneWidget);

      Navigator.of(
        tester.element(find.byKey(Appkeys.guestRestrictionModal)),
      ).pop();
      await tester.pumpAndSettle();

      await logOut(tester);
    },
  );
}
