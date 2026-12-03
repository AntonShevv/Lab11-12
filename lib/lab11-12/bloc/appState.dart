import 'package:equatable/equatable.dart';

import '../models/appUser.dart';
import '../models/favoriteItem.dart';
import '../models/post.dart';

const Object _unset = Object();

enum AppStatus { initial, loading, success, failure }

enum FormStatus { idle, submitting, success, failure }

class AppState extends Equatable {
  final AppStatus status;
  final String? errorMessage;
  final List<AppUser> users;
  final List<Post> posts;
  final List<FavoriteItem> favorites;
  final String? currentUserId;
  final String keyStorageLabel;
  final FormStatus formStatus;
  final String? formError;
  final String? lastDeletedPostId;
  final String? toast;

  const AppState({
    this.status = AppStatus.initial,
    this.errorMessage,
    this.users = const [],
    this.posts = const [],
    this.favorites = const [],
    this.currentUserId,
    this.keyStorageLabel = '',
    this.formStatus = FormStatus.idle,
    this.formError,
    this.lastDeletedPostId,
    this.toast,
  });

  AppState copyWith({
    AppStatus? status,
    Object? errorMessage = _unset,
    List<AppUser>? users,
    List<Post>? posts,
    List<FavoriteItem>? favorites,
    Object? currentUserId = _unset,
    String? keyStorageLabel,
    FormStatus? formStatus,
    Object? formError = _unset,
    Object? lastDeletedPostId = _unset,
    Object? toast = _unset,
  }) {
    return AppState(
      status: status ?? this.status,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      users: users ?? this.users,
      posts: posts ?? this.posts,
      favorites: favorites ?? this.favorites,
      currentUserId: identical(currentUserId, _unset)
          ? this.currentUserId
          : currentUserId as String?,
      keyStorageLabel: keyStorageLabel ?? this.keyStorageLabel,
      formStatus: formStatus ?? this.formStatus,
      formError: identical(formError, _unset)
          ? this.formError
          : formError as String?,
      lastDeletedPostId: identical(lastDeletedPostId, _unset)
          ? this.lastDeletedPostId
          : lastDeletedPostId as String?,
      toast: identical(toast, _unset) ? this.toast : toast as String?,
    );
  }

  bool get isLoading => status == AppStatus.loading;

  int get postCount => posts.length;

  AppUser? get currentUser =>
      currentUserId == null ? null : userById(currentUserId!);

  bool get canManagePosts => currentUser?.canManagePosts ?? false;

  bool get isSubmitting => formStatus == FormStatus.submitting;

  AppUser? userById(String userId) {
    for (final user in users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  Post? postById(String postId) {
    for (final post in posts) {
      if (post.id == postId) return post;
    }
    return null;
  }

  List<Post> postsOf(String userId) =>
      posts.where((post) => post.authorId == userId).toList();

  List<Post> favoritesOf(String userId) {
    final items = favorites.where((item) => item.userId == userId).toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return items
        .map((item) => postById(item.postId))
        .whereType<Post>()
        .toList();
  }

  List<Post> get favoritePosts =>
      currentUserId == null ? const [] : favoritesOf(currentUserId!);

  bool isFavorite(String postId) {
    final userId = currentUserId;
    if (userId == null) return false;
    return favorites.any(
      (item) => item.id == FavoriteItem.buildId(userId, postId),
    );
  }

  int favoriteCount(String postId) =>
      favorites.where((item) => item.postId == postId).length;

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    users,
    posts,
    favorites,
    currentUserId,
    keyStorageLabel,
    formStatus,
    formError,
    lastDeletedPostId,
    toast,
  ];
}
