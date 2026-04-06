/// Represents a single gallery image item.
class GalleryItemModel {
  const GalleryItemModel({
    required this.id,
    required this.imageUrl,
  });

  final String id;
  final String imageUrl;

  /// Convenience factory: uses the URL as the unique identity.
  factory GalleryItemModel.fromUrl(String url) =>
      GalleryItemModel(id: url, imageUrl: url);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GalleryItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
