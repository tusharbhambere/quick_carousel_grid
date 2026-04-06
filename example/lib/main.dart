import 'package:flutter/material.dart';
import 'package:quick_carousel_grid/quick_carousel_grid.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quick Carousel Grid Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _imageUrls = [
    'https://picsum.photos/id/1015/600/400',
    'https://picsum.photos/id/1016/600/400',
    'https://picsum.photos/id/1018/600/400',
    'https://picsum.photos/id/1020/600/400',
    'https://picsum.photos/id/1021/600/400',
    'https://picsum.photos/id/1024/600/400',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Carousel Grid')),
      body: const Center(
        child: CarouselGrid(
          height: 285,
          width: 400,
          listUrlImages: _imageUrls,
          titleGallery: 'Photo Gallery',
          iconBack: Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
    );
  }
}
