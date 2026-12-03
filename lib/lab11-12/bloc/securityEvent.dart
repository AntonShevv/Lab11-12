import 'package:equatable/equatable.dart';

abstract class SecurityEvent extends Equatable {
  const SecurityEvent();

  @override
  List<Object?> get props => const [];
}

class SecurityStarted extends SecurityEvent {
  const SecurityStarted();
}

class WrongKeyDemoRequested extends SecurityEvent {
  const WrongKeyDemoRequested();
}

class CompressionRequested extends SecurityEvent {
  const CompressionRequested();
}

class SnapshotRequested extends SecurityEvent {
  const SnapshotRequested();
}

class SecurityMessageShown extends SecurityEvent {
  const SecurityMessageShown();
}
