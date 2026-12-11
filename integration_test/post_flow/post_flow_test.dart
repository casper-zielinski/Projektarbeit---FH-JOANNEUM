import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/main.dart';
import 'package:flutterapp/service/authservice.dart';
import 'package:integration_test/integration_test.dart';

import '../firebase_emulator_setup.dart';
import '../util.dart';
import 'post_flow_util.dart';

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
    testWidgets('User sees the seeded example post', (tester) async {
      await FirebaseEmulatorSetup.seedInitialPost();

      await tester.pumpWidget(const MyApp());
      await waitForKeyText(
        tester,
        Appkeys.postText,
        'Seeded integration test post',
        reason: 'seeded post to appear in the feed',
      );

      expect(find.byKey(Appkeys.postText), findsOneWidget);
      expectPostAt(
        tester,
        0,
        username: 'testuser',
        text: 'Seeded integration test post',
        likes: 0,
        comments: 0,
      );
    });

    testWidgets('User writes a post via the Poster and sees it at the top', (
      tester,
    ) async {
      const username = 'PosterUser';
      final text = uniqueText('Poster post');

      await FirebaseEmulatorSetup.seedInitialPost();
      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: username);

      await submitPostViaPoster(tester, text);

      expectPostAt(
        tester,
        0,
        username: username,
        text: text,
        likes: 0,
        comments: 0,
      );
    });

    testWidgets('User writes a post via the post modal', (tester) async {
      const username = 'ModalUser';
      final text = uniqueText('Modal post');

      await FirebaseEmulatorSetup.seedInitialPost();
      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: username);

      await submitPostViaModal(tester, text);

      expect(find.byKey(Appkeys.postModal), findsNothing);
      expectPostAt(
        tester,
        0,
        username: username,
        text: text,
        likes: 0,
        comments: 0,
      );
    });

    testWidgets('User comments on a post and toggles the comments on and off', (
      tester,
    ) async {
      const username = 'CommentUser';
      final postText = uniqueText('Post to comment');
      final commentText = uniqueText('My comment');

      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: username);
      await submitPostViaPoster(tester, postText);
      expect(textOf(tester, find.byKey(Appkeys.commentCountBadge).first), '0');

      await submitComment(tester, commentText);

      await waitForKeyText(
        tester,
        Appkeys.commentCountBadge,
        '1',
        reason: 'comment count badge to be 1',
      );

      final toggle = find.byKey(Appkeys.toggleCommentsButton).first;

      // Comments are hidden by default.
      expect(containsText(toggle, showCommentsLabel), isTrue);
      expect(find.text(commentText), findsNothing);

      // Show comments.
      await tapVisible(tester, toggle);
      await waitForKeyText(
        tester,
        Appkeys.commentText,
        commentText,
        reason: 'comment to be shown',
      );
      expect(find.byKey(Appkeys.commentsList), findsOneWidget);
      expect(
        containsText(find.byKey(Appkeys.commentProfileName).first, username),
        isTrue,
      );
      expect(containsText(toggle, hideCommentsLabel), isTrue);

      // Hide comments again.
      await tapVisible(tester, toggle);
      expect(find.text(commentText), findsNothing);
      expect(find.byKey(Appkeys.commentText), findsNothing);
      expect(containsText(toggle, showCommentsLabel), isTrue);
    });

    testWidgets('User replies to a comment of another user', (tester) async {
      const authorA = 'AuthorA';
      const replierB = 'ReplierB';
      final commentText = uniqueText('Comment by A');
      final replyText = uniqueText('Reply by B');

      await tester.pumpWidget(const MyApp());

      // User A writes a post and a comment.
      await signUpNewUser(tester, username: authorA);
      await submitPostViaPoster(tester, uniqueText('Post by A'));
      await submitComment(tester, commentText);
      await logOutAndGoHome(tester);

      // User B replies to A's comment.
      await signUpNewUser(tester, username: replierB);
      await ensureCommentsShown(tester);
      await waitForKeyText(
        tester,
        Appkeys.commentText,
        commentText,
        reason: 'comment of A to be shown',
      );

      await submitReply(
        tester,
        replyText,
        openButton: Appkeys.commentReplyButton,
      );

      await waitForKeyText(
        tester,
        Appkeys.replyCountBadge,
        '1',
        reason: 'reply count badge to be 1',
      );
      expect(find.text(replyText), findsNothing);

      await ensureRepliesShown(tester);
      await waitForKeyText(
        tester,
        Appkeys.replyText,
        replyText,
        reason: 'reply of B to be shown',
      );
      expect(
        containsText(
          find.byKey(Appkeys.replyAuthorProfileName).first,
          replierB,
        ),
        isTrue,
        reason: 'reply author should be B',
      );
      expect(
        containsText(find.byKey(Appkeys.replyTargetProfileName).first, authorA),
        isTrue,
        reason: 'reply target should be A',
      );
    });

    testWidgets('User replies to a reply, shown on the same level', (
      tester,
    ) async {
      const authorA = 'AuthorA';
      const replierB = 'ReplierB';
      final commentText = uniqueText('Comment by A');
      final replyB = uniqueText('Reply by B');
      final replyA = uniqueText('Reply by A to B');

      await tester.pumpWidget(const MyApp());

      // User A writes a post and a comment.
      final credentialsA = await signUpNewUser(tester, username: authorA);
      await submitPostViaPoster(tester, uniqueText('Post by A'));
      await submitComment(tester, commentText);
      await logOutAndGoHome(tester);

      await signUpNewUser(tester, username: replierB);
      await ensureCommentsShown(tester);
      await submitReply(tester, replyB, openButton: Appkeys.commentReplyButton);
      await ensureRepliesShown(tester);
      await waitForKeyText(
        tester,
        Appkeys.replyText,
        replyB,
        reason: 'reply of B to be shown',
      );
      await logOutAndGoHome(tester);

      await logInAs(
        tester,
        email: credentialsA.email,
        password: credentialsA.password,
      );
      await goHome(tester);
      await ensureCommentsShown(tester);
      await ensureRepliesShown(tester);
      await submitReply(tester, replyA, openButton: Appkeys.replyCommentButton);

      await pumpUntil(
        tester,
        () => find.byKey(Appkeys.replyText).evaluate().length == 2,
        reason: 'both replies to be shown',
      );

      final replyTexts = [
        textOf(tester, find.byKey(Appkeys.replyText).at(0)),
        textOf(tester, find.byKey(Appkeys.replyText).at(1)),
      ];
      expect(replyTexts, containsAll([replyB, replyA]));
      final indexA = replyTexts.indexOf(replyA);

      expect(
        containsText(
          find.byKey(Appkeys.replyAuthorProfileName).at(indexA),
          authorA,
        ),
        isTrue,
        reason: 'reply-to-reply author should be A',
      );
      expect(
        containsText(
          find.byKey(Appkeys.replyTargetProfileName).at(indexA),
          replierB,
        ),
        isTrue,
        reason: 'reply-to-reply target should be B',
      );

      // Reply to comment and reply to reply are in the same list (same level).
      expect(
        identical(
          nearestListView(tester, find.byKey(Appkeys.replyText).at(0)),
          nearestListView(tester, find.byKey(Appkeys.replyText).at(1)),
        ),
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byKey(Appkeys.commentsList),
          matching: find.byKey(Appkeys.replyText),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('Post like flow with two users', (tester) async {
      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: 'LikerA');
      await submitPostViaPoster(tester, uniqueText('Post to like'));

      await runLikeFlow(
        tester,
        likeKey: Appkeys.likeButton,
        countKey: Appkeys.postLikeCount,
      );
    });

    testWidgets('Comment like flow with two users', (tester) async {
      final commentText = uniqueText('Comment to like');

      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: 'LikerA');
      await submitPostViaPoster(tester, uniqueText('Post with comment'));
      await submitComment(tester, commentText);
      await ensureCommentsShown(tester);
      await waitForKeyText(
        tester,
        Appkeys.commentText,
        commentText,
        reason: 'comment to be shown',
      );

      await runLikeFlow(
        tester,
        likeKey: Appkeys.commentLikeButton,
        countKey: Appkeys.commentLikeCount,
        prepareView: () => ensureCommentsShown(tester),
      );
    });

    testWidgets('Reply like flow with two users', (tester) async {
      final replyText = uniqueText('Reply to like');

      await tester.pumpWidget(const MyApp());
      await signUpNewUser(tester, username: 'LikerA');
      await submitPostViaPoster(tester, uniqueText('Post with reply'));
      await submitComment(tester, uniqueText('Comment with reply'));
      await ensureCommentsShown(tester);
      await submitReply(
        tester,
        replyText,
        openButton: Appkeys.commentReplyButton,
      );
      await ensureRepliesShown(tester);
      await waitForKeyText(
        tester,
        Appkeys.replyText,
        replyText,
        reason: 'reply to be shown',
      );

      await runLikeFlow(
        tester,
        likeKey: Appkeys.replyLikeButton,
        countKey: Appkeys.replyLikeCount,
        prepareView: () async {
          await ensureCommentsShown(tester);
          await ensureRepliesShown(tester);
        },
      );
    });
  });
}
