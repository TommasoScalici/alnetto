import 'dart:io';

import 'package:googleapis/androidpublisher/v3.dart';
import 'package:googleapis_auth/auth_io.dart';

/// Client abstraction for interacting with Google Play Console AndroidPublisher v3 API.
class PlayStorePublisherClient {
  PlayStorePublisherClient({
    required AutoRefreshingAuthClient authClient,
    this.packageName = 'dev.tommasoscalici.alnetto',
  }) : _authClient = authClient,
       _api = AndroidPublisherApi(authClient);

  final AutoRefreshingAuthClient _authClient;
  final AndroidPublisherApi _api;
  final String packageName;

  /// Closes the underlying HTTP client.
  void close() {
    _authClient.close();
  }

  /// Creates a new edit session on Google Play Console and returns the edit ID.
  Future<String> createEdit() async {
    try {
      final appEdit = await _api.edits.insert(AppEdit(), packageName);
      final editId = appEdit.id;
      if (editId == null || editId.isEmpty) {
        throw StateError('Google Play API returned an empty edit ID.');
      }
      return editId;
    } catch (e) {
      throw _wrapException('Failed to create Play Store edit transaction', e);
    }
  }

  /// Commits the active edit session, publishing changes.
  Future<void> commitEdit(String editId, {bool changesNotSentForReview = false}) async {
    try {
      await _api.edits.commit(
        packageName,
        editId,
        changesNotSentForReview: changesNotSentForReview ? true : null,
      );
    } catch (e) {
      throw _wrapException('Failed to commit Play Store edit $editId', e);
    }
  }

  /// Deletes and discards the active edit session without applying changes.
  Future<void> deleteEdit(String editId) async {
    try {
      await _api.edits.delete(packageName, editId);
    } catch (e) {
      throw _wrapException('Failed to delete Play Store edit $editId', e);
    }
  }

  /// Updates the store listing copy for a specific language locale.
  Future<Listing> updateListing({
    required String editId,
    required String language,
    required String title,
    required String shortDescription,
    required String fullDescription,
  }) async {
    final listing = Listing(
      language: language,
      title: title,
      shortDescription: shortDescription,
      fullDescription: fullDescription,
    );
    try {
      return await _api.edits.listings.update(listing, packageName, editId, language);
    } catch (e) {
      throw _wrapException('Failed to update listing for locale $language in edit $editId', e);
    }
  }

  /// Retrieves all configured store listings for the given edit session.
  Future<List<Listing>> getListings(String editId) async {
    try {
      final response = await _api.edits.listings.list(packageName, editId);
      return response.listings ?? <Listing>[];
    } catch (e) {
      throw _wrapException('Failed to list store listings in edit $editId', e);
    }
  }

  /// Deletes all existing images of a given type for a language locale.
  Future<void> deleteAllImages({
    required String editId,
    required String language,
    required String imageType,
  }) async {
    try {
      await _api.edits.images.deleteall(packageName, editId, language, imageType);
    } catch (e) {
      throw _wrapException(
        'Failed to delete existing images of type $imageType for $language in edit $editId',
        e,
      );
    }
  }

  /// Uploads an image file to the given edit session.
  Future<ImagesUploadResponse> uploadImage({
    required String editId,
    required String language,
    required String imageType,
    required File file,
  }) async {
    if (!file.existsSync()) {
      throw ArgumentError('Image file not found: ${file.path}');
    }

    try {
      final length = await file.length();
      final media = Media(file.openRead(), length, contentType: 'image/png');
      return await _api.edits.images.upload(
        packageName,
        editId,
        language,
        imageType,
        uploadMedia: media,
      );
    } catch (e) {
      throw _wrapException(
        'Failed to upload image ${file.path} as $imageType for $language in edit $editId',
        e,
      );
    }
  }

  /// Retrieves all release tracks and their current releases.
  Future<List<Track>> getTracks(String editId) async {
    try {
      final response = await _api.edits.tracks.list(packageName, editId);
      return response.tracks ?? <Track>[];
    } catch (e) {
      throw _wrapException('Failed to get release tracks in edit $editId', e);
    }
  }

  Exception _wrapException(String context, Object original) {
    if (original is DetailedApiRequestError) {
      return DetailedApiException('$context: [HTTP ${original.status}] ${original.message}');
    }
    return Exception('$context: $original');
  }
}

/// Specialized exception for formatted Google Play API errors.
class DetailedApiException implements Exception {
  DetailedApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
