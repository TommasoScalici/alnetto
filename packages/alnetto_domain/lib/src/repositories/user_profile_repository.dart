import 'package:alnetto_domain/src/entities/user_profile.dart';

/// Contract defining persistence operations for the active [UserProfile].
abstract interface class UserProfileRepository {
  /// Emits a reactive stream of the active [UserProfile] or `null` if none exists.
  Stream<UserProfile?> watchProfile();

  /// Retrieves the active [UserProfile], or `null` if none has been persisted yet.
  Future<UserProfile?> getProfile();

  /// Persists [profile], inserting if none exists or updating the active record.
  Future<void> saveProfile(UserProfile profile);

  /// Clears the user profile record from storage.
  Future<void> deleteProfile();
}
