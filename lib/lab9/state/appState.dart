import 'package:flutter/foundation.dart';

import '../data/hiveService.dart';
import '../models/appUser.dart';
import '../models/post.dart';

class AppState extends ChangeNotifier {
  AppState({HiveService? service})
    : _service = service ?? HiveService.instance {
    _service.addListener(notifyListeners);
  }

  final HiveService _service;

  AppUser? get currentUser => _service.currentUser;

  String? get currentUserId => _service.currentUserId;

  bool get canManagePosts => _service.canManagePosts;

  List<AppUser> get users => _service.users;

  List<Post> get posts => _service.posts;

  List<Post> get favoritePosts => _service.favoritePosts;

  int get postCount => _service.postsBox.length;

  String get keyStorageLabel => _service.keyStorageLabel;

  CompressionStats? get lastCompression => _service.lastCompression;

  List<Post> postsOf(String userId) => _service.postsOf(userId);

  List<Post> favoritesOf(String userId) => _service.favoritesOf(userId);

  int favoriteCount(String postId) => _service.favoriteCount(postId);

  bool isFavorite(String postId) => _service.isFavorite(postId);

  Post? postById(String postId) => _service.postsBox.get(postId);

  AppUser? userById(String userId) => _service.usersBox.get(userId);

  String? readCompressedSnapshot() => _service.readCompressedSnapshot();

  Future<String> correctKeyPreview() => _service.correctKeyPreview();

  Future<void> selectUser(String userId) => _service.selectUser(userId);

  Future<void> logout() => _service.logout();

  Future<void> updateUserRole(String userId, UserRole role) =>
      _service.updateUserRole(userId, role);

  Future<Post> createPost({
    required String description,
    required String location,
    required String imageAsset,
    required int likes,
    required int shares,
    required int comments,
  }) => _service.createPost(
    description: description,
    location: location,
    imageAsset: imageAsset,
    likes: likes,
    shares: shares,
    comments: comments,
  );

  Future<void> updatePost(Post post) => _service.updatePost(post);

  Future<void> deletePost(String postId) => _service.deletePost(postId);

  Future<void> toggleLike(Post post) => _service.toggleLike(post);

  Future<void> toggleFavorite(String postId) => _service.toggleFavorite(postId);

  Future<void> removeFavorite(String postId) => _service.removeFavorite(postId);

  Future<WrongKeyResult> readWithWrongKey() => _service.readWithWrongKey();

  Future<CompressionStats> compressPosts() => _service.compressPosts();

  @override
  void dispose() {
    _service.removeListener(notifyListeners);
    super.dispose();
  }
}
