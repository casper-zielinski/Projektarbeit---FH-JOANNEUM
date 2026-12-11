class ReplyTo {
  final String userId;
  final String userName;
  final String userUsername;
  final String textToReplyTo;
  final String? postId;
  final String? commentId;
  final String? replyId;

  const ReplyTo({
    required this.userId,
    required this.userName,
    required this.userUsername,
    required this.textToReplyTo,
    this.postId,
    this.commentId,
    this.replyId,
  });

  factory ReplyTo.fromMap(Map<String, dynamic> map) {
    return ReplyTo(
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userUsername: map['userUsername'] ?? '',
      textToReplyTo: map['textToReplyTo'] ?? '',
      postId: map['postId'] as String?,
      commentId: map['commentId'] as String?,
      replyId: map['replyId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userUsername': userUsername,
      'textToReplyTo': textToReplyTo,
      'postId': postId,
      'commentId': commentId,
      'replyId': replyId,
    };
  }
}
