import 'dart:async';

import 'package:alnetto_domain/src/entities/user_profile.dart';
import 'package:alnetto_domain/src/repositories/user_profile_repository.dart';

/// In-memory fake implementation of [UserProfileRepository] for tests and previews.
final class FakeUserProfileRepository implements UserProfileRepository {
  /// Creates a [FakeUserProfileRepository] optionally pre-seeded with [initialProfile].
  FakeUserProfileRepository({UserProfile? initialProfile})
    : _profile = initialProfile,
      _controller = StreamController<UserProfile?>.broadcast();

  UserProfile? _profile;
  final StreamController<UserProfile?> _controller;

  @override
  Future<UserProfile?> getProfile() async => _profile;

  @override
  Stream<UserProfile?> watchProfile() {
    return Stream.multi((controller) {
      controller.add(_profile);
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    _controller.add(profile);
  }

  @override
  Future<void> deleteProfile() async {
    _profile = null;
    _controller.add(null);
  }

  /// Closes the internal broadcast controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
