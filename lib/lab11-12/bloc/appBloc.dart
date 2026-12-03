import 'package:bloc/bloc.dart';

import '../data/hiveService.dart';
import '../models/appUser.dart';
import '../models/favoriteItem.dart';
import '../models/post.dart';
import 'appEvent.dart';
import 'appState.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc(this._repository) : super(const AppState()) {
    on<AppStarted>(_onStarted);
    on<AppReloaded>(_onReloaded);
    on<UserSelected>(_onUserSelected);
    on<LoggedOut>(_onLoggedOut);
    on<UserRoleChanged>(_onUserRoleChanged);
    on<PostLiked>(_onPostLiked);
    on<FavoriteToggled>(_onFavoriteToggled);
    on<PostDeleted>(_onPostDeleted);
    on<PostSubmitted>(_onPostSubmitted);
    on<FormResultConsumed>(_onFormResultConsumed);
    on<ToastShown>(_onToastShown);
  }

  final HiveService _repository;

  AppState _snapshot(AppState base, {AppStatus? status}) => base.copyWith(
    status: status ?? base.status,
    errorMessage: null,
    users: List<AppUser>.unmodifiable(_repository.users),
    posts: List<Post>.unmodifiable(_repository.posts),
    favorites: List<FavoriteItem>.unmodifiable(_repository.favorites),
    currentUserId: _repository.currentUserId,
    keyStorageLabel: _repository.keyStorageLabel,
  );

  Future<void> _onStarted(AppStarted event, Emitter<AppState> emit) async {
    emit(state.copyWith(status: AppStatus.loading, errorMessage: null));
    try {
      await _repository.init();
      emit(_snapshot(state, status: AppStatus.success));
    } on Object catch (error) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          errorMessage: 'Не удалось открыть боксы Hive: $error',
        ),
      );
    }
  }

  Future<void> _onReloaded(AppReloaded event, Emitter<AppState> emit) async {
    emit(_snapshot(state, status: AppStatus.success));
  }

  Future<void> _onUserSelected(
    UserSelected event,
    Emitter<AppState> emit,
  ) async {
    try {
      await _repository.selectUser(event.userId);
      emit(_snapshot(state));
    } on Object catch (error) {
      emit(state.copyWith(toast: '$error'));
    }
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AppState> emit) async {
    await _repository.logout();
    emit(_snapshot(state));
  }

  Future<void> _onUserRoleChanged(
    UserRoleChanged event,
    Emitter<AppState> emit,
  ) async {
    try {
      await _repository.updateUserRole(event.userId, event.role);
      emit(_snapshot(state));
    } on Object catch (error) {
      emit(state.copyWith(toast: '$error'));
    }
  }

  Future<void> _onPostLiked(PostLiked event, Emitter<AppState> emit) async {
    try {
      await _repository.toggleLike(event.post);
      emit(_snapshot(state));
    } on Object catch (error) {
      emit(state.copyWith(toast: '$error'));
    }
  }

  Future<void> _onFavoriteToggled(
    FavoriteToggled event,
    Emitter<AppState> emit,
  ) async {
    try {
      await _repository.toggleFavorite(event.postId);
      emit(_snapshot(state));
    } on Object catch (error) {
      emit(state.copyWith(toast: '$error'));
    }
  }

  Future<void> _onPostDeleted(PostDeleted event, Emitter<AppState> emit) async {
    emit(state.copyWith(lastDeletedPostId: null));
    try {
      await _repository.deletePost(event.postId);
      emit(
        _snapshot(state)
            .copyWith(lastDeletedPostId: event.postId, toast: 'Пост удалён'),
      );
    } on Object catch (error) {
      emit(state.copyWith(toast: '$error'));
    }
  }

  Future<void> _onPostSubmitted(
    PostSubmitted event,
    Emitter<AppState> emit,
  ) async {
    emit(state.copyWith(formStatus: FormStatus.submitting, formError: null));
    try {
      final original = event.original;
      if (original == null) {
        await _repository.createPost(
          description: event.description,
          location: event.location,
          imageAsset: event.imageAsset,
          likes: event.likes,
          shares: event.shares,
          comments: event.comments,
        );
      } else {
        final gallery = [
          event.imageAsset,
          ...original.gallery.where((asset) => asset != event.imageAsset),
        ];
        await _repository.updatePost(
          original.copyWith(
            description: event.description,
            location: event.location,
            imageAsset: event.imageAsset,
            likes: event.likes,
            shares: event.shares,
            comments: event.comments,
            gallery: gallery,
          ),
        );
      }
      emit(
        _snapshot(
          state,
          status: AppStatus.success,
        ).copyWith(formStatus: FormStatus.success),
      );
    } on Object catch (error) {
      emit(state.copyWith(formStatus: FormStatus.failure, formError: '$error'));
    }
  }

  void _onFormResultConsumed(FormResultConsumed event, Emitter<AppState> emit) {
    emit(state.copyWith(formStatus: FormStatus.idle, formError: null));
  }

  void _onToastShown(ToastShown event, Emitter<AppState> emit) {
    emit(state.copyWith(toast: null));
  }
}
