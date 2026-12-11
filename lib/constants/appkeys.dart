import 'package:flutter/foundation.dart';

class Appkeys {
  // Modals (Auth & Restrictions)
  static const loginModal = Key('login_modal');
  static const signUpModal = Key('sign_up_modal');
  static const commentModal = Key('comment_modal');
  static const signUpOrLoginModal = Key("sign_up_or_login_modal");
  static const guestRestrictionModal = Key('guest_restriction_modal');

  // Auth Buttons & Fields
  static const openLoginModalButton = Key('open_login_modal_button');
  static const openSignUpModalButton = Key('open_sign_up_modal_button');
  static const logoutButton = Key('log_out_button');
  static const loginAsGuestButton = Key('login_as_guest_button');
  static const switchToSignUpButton = Key('switch_to_sign_up_button');
  static const switchToLoginButton = Key('switch_to_login_button');
  static const emailTextField = Key('email_text_field');
  static const passwordTextField = Key('password_text_field');
  static const usernameTextField = Key('username_text_field'); // Sign Up only
  static const togglePasswordVisibilityButton = Key(
    'toggle_password_visibility_button',
  );
  static const logInButton = Key('login_button');
  static const signUpButton = Key('sign_up_button');
  static const signUpModalButtonsignupOrlogin = Key(
    "sign_up_modal_button_signuporlogin",
  );
  static const loginModalButtonsignupOrlogin = Key(
    "login_modal_button_signuporlogin",
  );

  // Navigation, Footer & Pages
  static const settingsButton = Key('settings_button');
  static const homebutton = Key('home_button');
  static const unauthenticatedFooter = Key('unauthenticated_footer');
  static const displayName = Key('username');
  static const email = Key("email");
  static const settingsPage = Key("settings_page");
  static const homePage = Key("home_page");

  // Poster (inline in the feed)
  static const poster = Key('poster');
  static const posterTextField = Key('poster_text_field');
  static const posterSubmitButton = Key('poster_submit_button');

  // Footer post button & post modal
  static const openPostModalButton = Key('open_post_modal_button');
  static const postModal = Key('post_modal');
  static const postModalTextField = Key('post_modal_text_field');
  static const postModalSubmitButton = Key('post_modal_submit_button');

  // SinglePost
  static const postProfileName = Key('post_profile_name');
  static const postText = Key('post_text');
  static const postLikeCount = Key('post_like_count');
  static const likeButton = Key('like_button');
  static const commentButton = Key("comment_button");
  static const toggleCommentsButton = Key('toggle_comments_button');
  static const commentCountBadge = Key('comment_count_badge');

  // Comment modal (Post -> Comment)
  static const commentModalTextField = Key('comment_modal_text_field');
  static const commentModalSubmitButton = Key('comment_modal_submit_button');

  // Comments section & single comment
  static const noCommentsPlaceholder = Key('no_comments_placeholder');
  static const commentsList = Key('comments_list');
  static const commentProfileName = Key('comment_profile_name');
  static const commentText = Key('comment_text');
  static const commentLikeCount = Key('comment_like_count');
  static const commentLikeButton = Key('comment_like_button');
  static const commentReplyButton = Key('comment_reply_button');
  static const toggleRepliesButton = Key('toggle_replies_button');
  static const replyCountBadge = Key('reply_count_badge');

  // Single reply
  static const replyAuthorProfileName = Key('reply_author_profile_name');
  static const replyTargetProfileName = Key('reply_target_profile_name');
  static const replyText = Key('reply_text');
  static const replyLikeCount = Key('reply_like_count');
  static const replyLikeButton = Key('reply_like_button');
  static const replyCommentButton = Key('reply_comment_button');

  // Reply modal (shared for Comment -> Reply and Reply -> Reply)
  static const replyModal = Key('reply_modal');
  static const replyModalTextField = Key('reply_modal_text_field');
  static const replyModalSubmitButton = Key('reply_modal_submit_button');
}
