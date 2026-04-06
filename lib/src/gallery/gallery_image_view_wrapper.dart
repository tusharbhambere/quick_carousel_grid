import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:infinite_carousel/infinite_carousel.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import 'gallery_item_model.dart';
import 'skeleton.dart';

/// Full-screen image viewer with a bottom carousel strip and pinch-to-zoom.
class GalleryImageViewWrapper extends StatefulWidget {
  const GalleryImageViewWrapper({
    super.key,
    required this.galleryItems,
    required this.initialIndex,
    required this.iconBack,
    required this.fit,
    required this.loop,
    required this.activeCarouselList,
    this.loadingBuilder,
    this.backgroundDecoration,
    this.titleGallery,
    this.downloadButton,
    this.scrollDirection = Axis.horizontal,
  });

  final List<GalleryItemModel> galleryItems;
  final int initialIndex;
  final Icon iconBack;
  final BoxFit fit;
  final bool loop;
  final bool activeCarouselList;
  final LoadingBuilder? loadingBuilder;
  final BoxDecoration? backgroundDecoration;
  final String? titleGallery;
  final ValueChanged<String>? downloadButton;
  final Axis scrollDirection;

  @override
  State<GalleryImageViewWrapper> createState() =>
      _GalleryImageViewWrapperState();
}

class _GalleryImageViewWrapperState extends State<GalleryImageViewWrapper> {
  static const _minScale = PhotoViewComputedScale.contained;
  static const _minScaleFactor = 0.8;
  static const _maxScaleFactor = 8.0;

  late final PageController _pageController;
  late final InfiniteScrollController _carouselController;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _carouselController =
        InfiniteScrollController(initialItem: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  void _onCarouselTap(int itemIndex) {
    _pageController.jumpToPage(itemIndex);
    if (!widget.loop) {
      _carouselController.animateToItem(
        itemIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPageChanged(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
      _carouselController.animateToItem(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildPhotoGallery(),
          SafeArea(child: _buildTopBar()),
          if (widget.activeCarouselList)
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildCarouselStrip(),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoGallery() {
    return Container(
      decoration: widget.backgroundDecoration,
      constraints: BoxConstraints.expand(
        height: MediaQuery.sizeOf(context).height,
      ),
      child: PhotoViewGallery.builder(
        scrollPhysics: const BouncingScrollPhysics(),
        builder: _buildPhotoPage,
        itemCount: widget.galleryItems.length,
        loadingBuilder: widget.loadingBuilder,
        backgroundDecoration: widget.backgroundDecoration,
        pageController: _pageController,
        scrollDirection: widget.scrollDirection,
        onPageChanged: _onPageChanged,
      ),
    );
  }

  Widget _buildTopBar() {
    return Align(
      alignment: Alignment.topLeft,
      child: Row(
        children: [
          _buildIconButton(
            margin: const EdgeInsets.only(top: 5, left: 5),
            onPressed: () => Navigator.maybePop(context),
            child: widget.iconBack,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5, left: 20),
              child: Text(
                widget.titleGallery ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 20),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (widget.downloadButton != null)
            _buildIconButton(
              margin: const EdgeInsets.only(top: 5, right: 5),
              onPressed: () => widget.downloadButton!(
                widget.galleryItems[_selectedIndex].imageUrl,
              ),
              child: const Icon(
                Icons.download_for_offline_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required EdgeInsets margin,
    required VoidCallback onPressed,
    required Widget child,
  }) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(onPressed: onPressed, icon: child),
    );
  }

  Widget _buildCarouselStrip() {
    return SizedBox(
      height: 100,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InfiniteCarousel.builder(
          itemCount: widget.galleryItems.length,
          itemExtent: 150,
          loop: widget.loop,
          controller: _carouselController,
          onIndexChanged: (index) {
            // Sync page view when user swipes the carousel strip itself.
            if (_selectedIndex != index) {
              setState(() => _selectedIndex = index);
              _pageController.jumpToPage(index);
            }
          },
          itemBuilder: (context, itemIndex, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => _onCarouselTap(itemIndex),
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(5),
                  child: CachedNetworkImage(
                    fit: widget.fit,
                    imageUrl: widget.galleryItems[itemIndex].imageUrl,
                    placeholder: (context, url) => const Skeleton(),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                    errorListener: (_) {},
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PhotoViewGalleryPageOptions _buildPhotoPage(BuildContext context, int index) {
    final item = widget.galleryItems[index];
    return PhotoViewGalleryPageOptions.customChild(
      child: CachedNetworkImage(
        imageUrl: item.imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) => const Skeleton(),
        errorWidget: (context, url, error) => const Icon(Icons.error),
        errorListener: (_) {},
      ),
      initialScale: _minScale,
      minScale: _minScale * _minScaleFactor,
      maxScale: PhotoViewComputedScale.covered * _maxScaleFactor,
      heroAttributes: PhotoViewHeroAttributes(tag: item.id),
    );
  }
}
