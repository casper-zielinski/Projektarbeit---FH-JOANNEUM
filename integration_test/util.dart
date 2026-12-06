import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';

Future<void> toSettingsPage(WidgetTester tester) async {
  final settingsButton = find.byKey(Appkeys.settingsButton);
  await tester.ensureVisible(settingsButton);
  await tester.pumpAndSettle();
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
  await tester.pump();
  await tester.tap(logOutButton);

  await pumpUntil(
    tester,
    () => find.byKey(Appkeys.unauthenticatedFooter).evaluate().isNotEmpty,
    reason: 'logout to finish (unauthenticated footer visible)',
  );
  expect(find.byKey(Appkeys.unauthenticatedFooter), findsOneWidget);
}

bool isObscured(WidgetTester tester) {
  return tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(Appkeys.passwordTextField),
          matching: find.byType(EditableText),
        ),
      )
      .obscureText;
}

String settingsFieldText(WidgetTester tester, Key key) {
  return tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;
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
  await tester.tap(target);
  await tester.pumpAndSettle();
}

const String defaultTestPassword = 'secret1234!';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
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

Color? iconColorOf(WidgetTester tester, Finder button) {
  return tester
      .widget<Icon>(
        find
            .descendant(
              of: button,
              matching: find.byType(Icon),
              matchRoot: true,
            )
            .first,
      )
      .color;
}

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

void expectPostAt(
  WidgetTester tester,
  int index, {
  required String username,
  required String text,
  required int likes,
  required int comments,
}) {
  expect(
    containsText(find.byKey(Appkeys.postProfileName).at(index), username),
    isTrue,
    reason: 'post $index should show username "$username"',
  );
  expect(textOf(tester, find.byKey(Appkeys.postText).at(index)), text);
  expect(textOf(tester, find.byKey(Appkeys.postLikeCount).at(index)), '$likes');
  expect(
    textOf(tester, find.byKey(Appkeys.commentCountBadge).at(index)),
    '$comments',
  );
}

Future<void> submitPostViaPoster(WidgetTester tester, String text) async {
  expect(find.byKey(Appkeys.poster), findsOneWidget);
  await tester.enterText(find.byKey(Appkeys.posterTextField), text);
  await tester.pump();
  await tapVisible(tester, find.byKey(Appkeys.posterSubmitButton));
  await waitForKeyText(
    tester,
    Appkeys.postText,
    text,
    reason: 'new post "$text" to appear at the top of the feed',
  );
}

Future<void> submitPostViaModal(WidgetTester tester, String text) async {
  expect(find.byKey(Appkeys.postModal), findsNothing);
  await tapVisible(tester, find.byKey(Appkeys.openPostModalButton));
  expect(find.byKey(Appkeys.postModal), findsOneWidget);

  await tester.enterText(find.byKey(Appkeys.postModalTextField), text);
  await tester.pump();
  await tester.tap(find.byKey(Appkeys.postModalSubmitButton));

  await pumpUntil(
    tester,
    () => find.byKey(Appkeys.postModal).evaluate().isEmpty,
    reason: 'post modal to close after submitting',
  );
  expect(find.byKey(Appkeys.postModal), findsNothing);
  await waitForKeyText(
    tester,
    Appkeys.postText,
    text,
    reason: 'new post "$text" to appear at the top of the feed',
  );
}

Future<void> submitComment(
  WidgetTester tester,
  String text, {
  int postIndex = 0,
}) async {
  expect(find.byKey(Appkeys.commentModal), findsNothing);
  await tapVisible(tester, find.byKey(Appkeys.commentButton).at(postIndex));
  expect(find.byKey(Appkeys.commentModal), findsOneWidget);

  await tester.enterText(find.byKey(Appkeys.commentModalTextField), text);
  await tester.pump();
  await tester.tap(find.byKey(Appkeys.commentModalSubmitButton));

  await pumpUntil(
    tester,
    () => find.byKey(Appkeys.commentModal).evaluate().isEmpty,
    reason: 'comment modal to close after submitting',
  );
  expect(find.byKey(Appkeys.commentModal), findsNothing);
}

Future<void> submitReply(
  WidgetTester tester,
  String text, {
  required Key openButton,
  int index = 0,
}) async {
  expect(find.byKey(Appkeys.replyModal), findsNothing);
  await tapVisible(tester, find.byKey(openButton).at(index));
  expect(find.byKey(Appkeys.replyModal), findsOneWidget);

  await tester.enterText(find.byKey(Appkeys.replyModalTextField), text);
  await tester.pump();
  await tester.tap(find.byKey(Appkeys.replyModalSubmitButton));

  await pumpUntil(
    tester,
    () => find.byKey(Appkeys.replyModal).evaluate().isEmpty,
    reason: 'reply modal to close after submitting',
  );
  expect(find.byKey(Appkeys.replyModal), findsNothing);
}

const String showCommentsLabel = 'Show Comments';
const String hideCommentsLabel = 'Hide Comments';

Future<void> ensureCommentsShown(
  WidgetTester tester, {
  int postIndex = 0,
}) async {
  await pumpUntil(
    tester,
    () =>
        find.byKey(Appkeys.toggleCommentsButton).evaluate().length > postIndex,
    reason: 'comment toggle of post $postIndex to be visible',
  );
  final toggle = find.byKey(Appkeys.toggleCommentsButton).at(postIndex);
  if (containsText(toggle, showCommentsLabel)) {
    await tapVisible(tester, toggle);
  }
  expect(containsText(toggle, hideCommentsLabel), isTrue);
}

Element nearestListView(WidgetTester tester, Finder finder) => tester.element(
  find.ancestor(of: finder, matching: find.byType(ListView)).first,
);

Future<void> runLikeFlow(
  WidgetTester tester, {
  required Key likeKey,
  required Key countKey,
  Future<void> Function()? prepareView,
}) async {
  Finder likeButton() => find.byKey(likeKey).first;

  await prepareView?.call();
  expect(textOf(tester, find.byKey(countKey).first), '0');
  expect(iconColorOf(tester, likeButton()), isNot(AppColors.primaryBlue));

  // User A likes.
  await tapVisible(tester, likeButton());
  await waitForKeyText(tester, countKey, '1', reason: 'like count to be 1');
  expect(iconColorOf(tester, likeButton()), AppColors.primaryBlue);

  // After logging out the count stays the same but the button is not blue.
  await logOutAndGoHome(tester);
  await prepareView?.call();
  await waitForKeyText(
    tester,
    countKey,
    '1',
    reason: 'like count to stay 1 after log out',
  );
  expect(iconColorOf(tester, likeButton()), isNot(AppColors.primaryBlue));

  // User B signs up and likes the same item.
  await signUpNewUser(tester, username: 'LikerB');
  await prepareView?.call();
  expect(iconColorOf(tester, likeButton()), isNot(AppColors.primaryBlue));
  await tapVisible(tester, likeButton());
  await waitForKeyText(tester, countKey, '2', reason: 'like count to be 2');
  expect(iconColorOf(tester, likeButton()), AppColors.primaryBlue);
}

String uniqueText(String prefix) =>
    '$prefix ${DateTime.now().microsecondsSinceEpoch}';
