import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_carousel_grid/quick_carousel_grid.dart';

void main() {
  group('GalleryItemModel', () {
    test('fromUrl sets id equal to url', () {
      const url = 'https://example.com/image.jpg';
      final model = GalleryItemModel.fromUrl(url);

      expect(model.id, url);
      expect(model.imageUrl, url);
    });

    test('equality is based on id', () {
      const a = GalleryItemModel(id: '1', imageUrl: 'https://a.com/1.jpg');
      const b = GalleryItemModel(id: '1', imageUrl: 'https://b.com/2.jpg');
      const c = GalleryItemModel(id: '2', imageUrl: 'https://a.com/1.jpg');

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('hashCode is consistent with equality', () {
      const a = GalleryItemModel(id: '1', imageUrl: 'https://a.com/1.jpg');
      const b = GalleryItemModel(id: '1', imageUrl: 'https://b.com/2.jpg');

      expect(a.hashCode, b.hashCode);
    });
  });

  group('CarouselGrid widget', () {
    testWidgets('renders nothing when listUrlImages is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CarouselGrid(
              width: 400,
              iconBack: Icon(Icons.arrow_back),
            ),
          ),
        ),
      );

      // Should render a SizedBox.shrink (no grid visible).
      expect(find.byType(GridView), findsNothing);
    });

    testWidgets('renders nothing when listUrlImages is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CarouselGrid(
              width: 400,
              listUrlImages: [],
              iconBack: Icon(Icons.arrow_back),
            ),
          ),
        ),
      );

      expect(find.byType(GridView), findsNothing);
    });

    testWidgets('renders a GridView when images are provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CarouselGrid(
              width: 400,
              height: 285,
              listUrlImages: [
                'https://example.com/1.jpg',
                'https://example.com/2.jpg',
              ],
              iconBack: Icon(Icons.arrow_back),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('shows overflow badge when more than 4 images',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CarouselGrid(
              width: 400,
              height: 285,
              listUrlImages: [
                'https://example.com/1.jpg',
                'https://example.com/2.jpg',
                'https://example.com/3.jpg',
                'https://example.com/4.jpg',
                'https://example.com/5.jpg',
                'https://example.com/6.jpg',
              ],
              iconBack: Icon(Icons.arrow_back),
            ),
          ),
        ),
      );

      await tester.pump();

      // The overflow badge should display "+2" (6 images - 4 visible = 2).
      expect(find.text('+2'), findsOneWidget);
    });

    testWidgets('respects custom width and height',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CarouselGrid(
              width: 300,
              height: 200,
              listUrlImages: ['https://example.com/1.jpg'],
              iconBack: Icon(Icons.arrow_back),
            ),
          ),
        ),
      );

      await tester.pump();

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(sizedBox.width, 300);
      expect(sizedBox.height, 200);
    });
  });
}
