import 'package:equatable/equatable.dart';

import '../models/appUser.dart';
import '../models/post.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => const [];
}

class AppStarted extends AppEvent {
  const AppStarted();
}

class AppReloaded extends AppEvent {
  const AppReloaded();
}

class UserSelected extends AppEvent {
  final String userId;

  const UserSelected(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoggedOut extends AppEvent {
  const LoggedOut();
}

class UserRoleChanged extends AppEvent {
  final String userId;
  final UserRole role;

  const UserRoleChanged(this.userId, this.role);

  @override
  List<Object?> get props => [userId, role];
}

class PostLiked extends AppEvent {
  final Post post;

  const PostLiked(this.post);

  @override
  List<Object?> get props => [post.id, post.liked, post.likes];
}

class FavoriteToggled extends AppEvent {
  final String postId;

  const FavoriteToggled(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PostDeleted extends AppEvent {
  final String postId;

  const PostDeleted(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PostSubmitted extends AppEvent {
  final String description;
  final String location;
  final String imageAsset;
  final int likes;
  final int shares;
  final int comments;
  final Post? original;

  const PostSubmitted({
    required this.description,
    required this.location,
    required this.imageAsset,
    required this.likes,
    required this.shares,
    required this.comments,
    this.original,
  });

  @override
  List<Object?> get props => [
    description,
    location,
    imageAsset,
    likes,
    shares,
    comments,
    original?.id,
  ];
}

class FormResultConsumed extends AppEvent {
  const FormResultConsumed();
}

class ToastShown extends AppEvent {
  const ToastShown();
}
