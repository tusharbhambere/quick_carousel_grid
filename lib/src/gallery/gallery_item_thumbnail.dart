import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'gallery_item_model.dart';
import 'skeleton.dart';

/// Renders a single image thumbnail with a Hero transition tag.
class GalleryItemThumbnail extends StatelessWidget {
  const GalleryItemThumbnail({
    super.key,
    required this.galleryItem,
    this.onTap,
  });

  final GalleryItemModel galleryItem;
  final GestureTapCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Hero(
        tag: galleryItem.id,
        child: CachedNetworkImage(
          fit: BoxFit.cover,
          imageUrl: galleryItem.imageUrl,
          placeholder: (context, url) => const Skeleton(),
          errorWidget: (context, url, error) => const Icon(Icons.error),
          errorListener: (_) {},
        ),
      ),
    );
  }
}
