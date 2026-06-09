/// Phase 6 placeholder for Google Drive, Dropbox, and other cloud providers.
///
/// Planned API:
/// - [CloudStorageProvider.authenticate]
/// - [CloudStorageProvider.browse]
/// - [CloudStorageProvider.importToPlaylist]
///
/// See [docs/architecture.md](../../../../docs/architecture.md) for integration notes.
abstract class CloudStorageProvider {
  String get name;

  Future<bool> authenticate();

  Future<List<CloudFile>> browse({String? folderId});

  Future<String> downloadToLocal(CloudFile file);
}

class CloudFile {
  const CloudFile({
    required this.id,
    required this.name,
    required this.isFolder,
  });

  final String id;
  final String name;
  final bool isFolder;
}

/// Not implemented — cloud import deferred to Phase 6.
class CloudStorageUnavailable implements CloudStorageProvider {
  @override
  String get name => 'unavailable';

  @override
  Future<bool> authenticate() async => false;

  @override
  Future<List<CloudFile>> browse({String? folderId}) async => [];

  @override
  Future<String> downloadToLocal(CloudFile file) async {
    throw UnsupportedError('Cloud storage is not yet available.');
  }
}
