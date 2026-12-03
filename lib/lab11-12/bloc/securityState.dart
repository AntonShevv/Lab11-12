import 'package:equatable/equatable.dart';

import '../data/hiveService.dart';

enum SecurityStatus { initial, loading, success, failure }

class SecurityState extends Equatable {
  final SecurityStatus status;
  final String keyPreview;
  final WrongKeyResult? wrongKeyResult;
  final CompressionStats? stats;
  final String? snapshot;
  final String? message;
  final String? error;
  final String keyStorageLabel;
  final int postCount;

  const SecurityState({
    this.status = SecurityStatus.initial,
    this.keyPreview = '…',
    this.wrongKeyResult,
    this.stats,
    this.snapshot,
    this.message,
    this.error,
    this.keyStorageLabel = '—',
    this.postCount = 0,
  });

  bool get busy => status == SecurityStatus.loading;

  SecurityState copyWith({
    SecurityStatus? status,
    String? keyPreview,
    WrongKeyResult? wrongKeyResult,
    CompressionStats? stats,
    String? snapshot,
    String? message,
    String? error,
    String? keyStorageLabel,
    int? postCount,
  }) {
    return SecurityState(
      status: status ?? this.status,
      keyPreview: keyPreview ?? this.keyPreview,
      wrongKeyResult: wrongKeyResult ?? this.wrongKeyResult,
      stats: stats ?? this.stats,
      snapshot: snapshot ?? this.snapshot,
      message: message ?? this.message,
      error: error ?? this.error,
      keyStorageLabel: keyStorageLabel ?? this.keyStorageLabel,
      postCount: postCount ?? this.postCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    keyPreview,
    wrongKeyResult,
    stats,
    snapshot,
    message,
    error,
    keyStorageLabel,
    postCount,
  ];
}
