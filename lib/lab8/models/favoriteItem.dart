class FavoriteItem {
  final String id;
  final String userId;
  final String postId;
  final int addedAt;

  const FavoriteItem({
    required this.id,
    required this.userId,
    required this.postId,
    required this.addedAt,
  });

  static String buildId(String userId, String postId) => '${userId}__$postId';
}
