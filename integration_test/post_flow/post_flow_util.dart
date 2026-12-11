import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';

import '../util.dart';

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
const String showRepliesLabel = 'Show Replies';
const String hideRepliesLabel = 'Hide Replies';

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

Future<void> ensureRepliesShown(
  WidgetTester tester, {
  int commentIndex = 0,
}) async {
  await pumpUntil(
    tester,
    () =>
        find.byKey(Appkeys.toggleRepliesButton).evaluate().length >
        commentIndex,
    reason: 'reply toggle of comment $commentIndex to be visible',
  );
  final toggle = find.byKey(Appkeys.toggleRepliesButton).at(commentIndex);
  if (containsText(toggle, showRepliesLabel)) {
    await tapVisible(tester, toggle);
  }
  expect(containsText(toggle, hideRepliesLabel), isTrue);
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
