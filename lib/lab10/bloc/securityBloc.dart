import 'package:bloc/bloc.dart';

import '../data/hiveService.dart';
import 'securityEvent.dart';
import 'securityState.dart';

class SecurityBloc extends Bloc<SecurityEvent, SecurityState> {
  SecurityBloc(this._repository) : super(const SecurityState()) {
    on<SecurityStarted>(_onStarted);
    on<WrongKeyDemoRequested>(_onWrongKeyDemoRequested);
    on<CompressionRequested>(_onCompressionRequested);
    on<SnapshotRequested>(_onSnapshotRequested);
    on<SecurityMessageShown>(_onMessageShown);
  }

  final HiveService _repository;

  Future<void> _onStarted(
    SecurityStarted event,
    Emitter<SecurityState> emit,
  ) async {
    emit(state.copyWith(status: SecurityStatus.loading, error: null));
    try {
      final preview = await _repository.correctKeyPreview();
      emit(
        state.copyWith(
          status: SecurityStatus.success,
          keyPreview: preview,
          stats: _repository.lastCompression,
          keyStorageLabel: _repository.keyStorageLabel,
          postCount: _repository.postsBox.length,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          status: SecurityStatus.failure,
          error: 'Не удалось прочитать ключ: $error',
        ),
      );
    }
  }

  Future<void> _onWrongKeyDemoRequested(
    WrongKeyDemoRequested event,
    Emitter<SecurityState> emit,
  ) async {
    emit(state.copyWith(status: SecurityStatus.loading, error: null));
    try {
      final result = await _repository.readWithWrongKey();
      emit(
        state.copyWith(
          status: SecurityStatus.success,
          wrongKeyResult: result,
          message: 'Боксы переоткрыты с правильным ключом',
          keyStorageLabel: _repository.keyStorageLabel,
          postCount: _repository.postsBox.length,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          status: SecurityStatus.failure,
          error: 'Чтение с другим ключом не удалось: $error',
        ),
      );
    }
  }

  Future<void> _onCompressionRequested(
    CompressionRequested event,
    Emitter<SecurityState> emit,
  ) async {
    emit(state.copyWith(status: SecurityStatus.loading, error: null));
    try {
      final stats = await _repository.compressPosts();
      emit(
        state.copyWith(
          status: SecurityStatus.success,
          stats: stats,
          message: 'Данные сжаты gzip',
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          status: SecurityStatus.failure,
          error: 'Сжатие не удалось: $error',
        ),
      );
    }
  }

  void _onSnapshotRequested(
    SnapshotRequested event,
    Emitter<SecurityState> emit,
  ) {
    final snapshot = _repository.readCompressedSnapshot();
    if (snapshot == null) {
      emit(
        state.copyWith(
          status: SecurityStatus.failure,
          message: 'Сначала сожмите данные',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: SecurityStatus.success,
        snapshot: snapshot,
        error: null,
      ),
    );
  }

  void _onMessageShown(
    SecurityMessageShown event,
    Emitter<SecurityState> emit,
  ) {
    emit(state.copyWith(message: null));
  }
}
