import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:alchemy_luxury_eyewear/main.dart';

void main() {
  testWidgets('Alchemy Luxury Eyewear renders shared header, footer, and all 7 pages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const AlchemyLuxuryEyewearApp());
    await tester.pump();

    // Shared Header & Footer present on Home
    expect(find.text('ALCHEMY'), findsWidgets);
    expect(find.text('Book Eye Test'), findsWidgets);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);
    expect(find.text('See Luxury'), findsOneWidget);
    expect(find.text('Best Sellers'), findsOneWidget);

    // 2. Navigate to Collections
    await tester.tap(find.text('Collections').first);
    await tester.pump();
    expect(find.text('Our Collections'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // 3. Open Product Detail page by tapping Aviator Classic card
    await tester.tap(find.text('Aviator Classic').first);
    await tester.pump();
    expect(find.text('Select Lens Type'), findsOneWidget);
    expect(find.text('Complete The Look'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // 4. Navigate to Brands
    await tester.tap(find.text('Brands').first);
    await tester.pump();
    expect(find.text('Luxury Brands, One Destination'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // 5. Navigate to About
    await tester.tap(find.text('About').first);
    await tester.pump();
    expect(find.text('Our Story'), findsOneWidget);
    expect(find.text('A Vision Crafted with Clarity'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // 6. Navigate to Contact & Book Eye Test
    await tester.tap(find.text('Contact').first);
    await tester.pump();
    expect(find.text('Book Your Free Eye Test'), findsOneWidget);
    expect(find.text('Store Information'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // 7. Navigate to Cart & Checkout
    await tester.tap(find.byIcon(Icons.shopping_bag_outlined).first);
    await tester.pump();
    expect(find.text('Order Summary'), findsOneWidget);
    expect(find.text('Delivery Information'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);
  });
}
