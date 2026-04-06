import 'package:flutter/material.dart';

import 'gallery/gallery_image_view_wrapper.dart';
import 'gallery/gallery_item_model.dart';
import 'gallery/gallery_item_thumbnail.dart';

/// A compact grid that shows up to 4 images, with a +N overflow badge on the
/// fourth cell. Tapping any image opens a full-screen photo viewer.
class CarouselGrid extends StatefulWidget {
  const CarouselGrid({
    super.key,
    required this.width,
    required this.iconBack,
    this.listUrlImages,
    this.height = 285,
    this.gridCount = 2,
    this.gridMainSpacing = 5.0,
    this.gridCrossSpacing = 5.0,
    this.gridMainExtent = 130.0,
    this.titleGallery,
    this.fitCarouselList = BoxFit.cover,
    this.loopCarouselList = true,
    this.activeCarouselList = true,
    this.downloadButton,
  });

  /// Total width the grid will occupy.
  final double width;

  /// Total height the grid will occupy.
  final double height;

  /// Number of columns in the grid.
  final int gridCount;

  /// Main-axis extent (row height) for each grid cell.
  final double gridMainExtent;

  /// Vertical spacing between grid cells.
  final double gridMainSpacing;

  /// Horizontal spacing between grid cells.
  final double gridCrossSpacing;

  /// Image URLs to display.
  final List<String>? listUrlImages;

  /// Title shown in the full-screen viewer app-bar area.
  final String? titleGallery;

  /// Back-button icon used in the full-screen viewer.
  final Icon iconBack;

  /// Called with the current image URL when the download button is pressed.
  final ValueChanged<String>? downloadButton;

  /// BoxFit for the carousel thumbnail strip inside the full-screen viewer.
  final BoxFit fitCarouselList;

  /// Whether the carousel thumbnail strip loops.
  final bool loopCarouselList;

  /// Whether to show the bottom carousel strip in the full-screen viewer.
  final bool activeCarouselList;

  @override
  State<CarouselGrid> createState() => _CarouselGridState();
}

class _CarouselGridState extends State<CarouselGrid> {
  late List<GalleryItemModel> _galleryItems;

  @override
  void initState() {
    super.initState();
    _galleryItems = _buildItemsList(widget.listUrlImages);
  }

  @override
  void didUpdateWidget(CarouselGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listUrlImages != widget.listUrlImages) {
      setState(() {
        _galleryItems = _buildItemsList(widget.listUrlImages);
      });
    }
  }

  static List<GalleryItemModel> _buildItemsList(List<String>? urls) {
    if (urls == null || urls.isEmpty) return const [];
    return [
      for (final url in urls) GalleryItemModel.fromUrl(url),
    ];
  }

  void _openImageFullScreen(int index) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GalleryImageViewWrapper(
          titleGallery: widget.titleGallery,
          galleryItems: _galleryItems,
          backgroundDecoration: const BoxDecoration(color: Colors.black),
          initialIndex: index,
          iconBack: widget.iconBack,
          downloadButton: widget.downloadButton,
          fit: widget.fitCarouselList,
          loop: widget.loopCarouselList,
          activeCarouselList: widget.activeCarouselList,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_galleryItems.isEmpty) return const SizedBox.shrink();

    // We never show more than 4 cells in the grid.
    final visibleCount = _galleryItems.length > 4 ? 4 : _galleryItems.length;

    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: GridView.builder(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: visibleCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.gridCount,
            crossAxisSpacing: widget.gridCrossSpacing,
            mainAxisSpacing: widget.gridMainSpacing,
            mainAxisExtent: widget.gridMainExtent,
          ),
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(4),
              child: _galleryItems.length > 4 && index == 3
                  ? _OverflowBadgeCell(
                      galleryItem: _galleryItems[index],
                      overflowCount: _galleryItems.length - 4,
                      onTap: () => _openImageFullScreen(index),
                    )
                  : GalleryItemThumbnail(
                      galleryItem: _galleryItems[index],
                      onTap: () => _openImageFullScreen(index),
                    ),
            );
          },
        ),
      ),
    );
  }
}

/// The 4th cell when there are more than 4 images; shows "+N" overlay.
class _OverflowBadgeCell extends StatelessWidget {
  const _OverflowBadgeCell({
    required this.galleryItem,
    required this.overflowCount,
    required this.onTap,
  });

  final GalleryItemModel galleryItem;
  final int overflowCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        alignment: AlignmentDirectional.center,
        children: [
          GalleryItemThumbnail(galleryItem: galleryItem),
          ColoredBox(
            color: Colors.black.withValues(alpha: 0.7),
            child: Center(
              child: Text(
                '+$overflowCount',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
