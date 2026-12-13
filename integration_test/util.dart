import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/toastservice.dart';

Future<void> dismissToast(WidgetTester tester) async {
  Toastservice.dismiss();
  await tester.pump();
}

Future<void> toSettingsPage(WidgetTester tester) async {
  final settingsButton = find.byKey(Appkeys.settingsButton);
  await tester.ensureVisible(settingsButton);
  await tester.pumpAndSettle();
  await dismissToast(tester);
  await tester.tap(settingsButton);
  await tester.pumpAndSettle();
}

Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 15),
  required String reason,
}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) {
      fail('Timed out after $timeout waiting for $reason');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

Future<void> fillAndSubmitSignUp(
  WidgetTester tester, {
  required String username,
  required String email,
  required String password,
}) async {
  expect(find.byKey(Appkeys.signUpModal), findsOneWidget);
  await tester.enterText(find.byKey(Appkeys.usernameTextField), username);
  await tester.enterText(find.byKey(Appkeys.emailTextField), email);
  await tester.enterText(find.byKey(Appkeys.passwordTextField), password);
  await tester.pump(); // rebuild so the submit button becomes enabled
  await tester.tap(find.byKey(Appkeys.signUpButton));
  await pumpUntil(
    tester,
    () =>
        find.byKey(Appkeys.unauthenticatedFooter).evaluate().isEmpty &&
        find.byKey(Appkeys.signUpModal).evaluate().isEmpty,
    reason: 'sign up to finish (footer authenticated and modal closed)',
  );
}

Future<void> fillAndSubmitLogin(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  expect(find.byKey(Appkeys.loginModal), findsOneWidget);
  await tester.enterText(find.byKey(Appkeys.emailTextField), email);
  await tester.enterText(find.byKey(Appkeys.passwordTextField), password);
  await tester.pump(); // rebuild so the submit button becomes enabled
  await tester.tap(find.byKey(Appkeys.logInButton));
  await pumpUntil(
    tester,
    () =>
        find.byKey(Appkeys.unauthenticatedFooter).evaluate().isEmpty &&
        find.byKey(Appkeys.loginModal).evaluate().isEmpty,
    reason: 'login to finish (footer authenticated and modal closed)',
  );
}

Future<void> logOut(WidgetTester tester) async {
  await toSettingsPage(tester);

  final logOutButton = find.byKey(Appkeys.logoutButton);
  await tester.ensureVisible(logOutButton);
  await tester.pumpAndSettle();
  await dismissToast(tester);
  await tester.tap(logOutButton);

  await pumpUntil(
    tester,
    () => find.byKey(Appkeys.unauthenticatedFooter).evaluate().isNotEmpty,
    reason: 'logout to finish (unauthenticated footer visible)',
  );
  expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);
}

Future<void> waitForAndTapFirst(
  WidgetTester tester,
  Key key, {
  required String reason,
}) async {
  await pumpUntil(
    tester,
    () => find.byKey(key).evaluate().isNotEmpty,
    reason: reason,
  );
  final target = find.byKey(key).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await dismissToast(tester);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

const String defaultTestPassword = 'secret1234!';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await dismissToast(tester);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> goHome(WidgetTester tester) async {
  await tapVisible(tester, find.byKey(Appkeys.homebutton));
  expect(find.byKey(Appkeys.homePage), findsOneWidget);
}

Future<({String email, String password})> signUpNewUser(
  WidgetTester tester, {
  required String username,
}) async {
  final email =
      '${username.toLowerCase()}.${DateTime.now().microsecondsSinceEpoch}@example.com';
  await tapVisible(tester, find.byKey(Appkeys.openSignUpModalButton));
  await fillAndSubmitSignUp(
    tester,
    username: username,
    email: email,
    password: defaultTestPassword,
  );
  return (email: email, password: defaultTestPassword);
}

Future<void> logInAs(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tapVisible(tester, find.byKey(Appkeys.openLoginModalButton));
  await fillAndSubmitLogin(tester, email: email, password: password);
}

Future<void> logOutAndGoHome(WidgetTester tester) async {
  await logOut(tester);
  await goHome(tester);
}

String textOf(WidgetTester tester, Finder finder) {
  final text = tester.widget<Text>(
    find
        .descendant(of: finder, matching: find.byType(Text), matchRoot: true)
        .first,
  );
  return text.data ?? text.textSpan?.toPlainText() ?? '';
}

bool containsText(Finder finder, String text) => find
    .descendant(of: finder, matching: find.text(text), matchRoot: true)
    .evaluate()
    .isNotEmpty;

Future<void> waitForKeyText(
  WidgetTester tester,
  Key key,
  String expected, {
  int index = 0,
  required String reason,
}) async {
  await pumpUntil(tester, () {
    final finder = find.byKey(key);
    if (finder.evaluate().length <= index) return false;
    return textOf(tester, finder.at(index)) == expected;
  }, reason: reason);
}

String uniqueText(String prefix) =>
    '$prefix ${DateTime.now().microsecondsSinceEpoch}';
