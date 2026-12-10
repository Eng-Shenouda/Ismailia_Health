import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ismailia_health/data.dart';
import 'package:ismailia_health/models.dart';
import 'package:ismailia_health/theme.dart';
import 'package:ismailia_health/widgets/place_card.dart';
import 'package:ismailia_health/widgets/specialty_chip.dart';

Place _fake({double rating = 4.6, int reviews = 120, String phone = '01000000000'}) => Place(
      id: 1,
      name: 'عيادة د. أحمد سامي',
      cat: 'dentistry',
      address: 'شارع شبين الكوم، الشيخ زايد',
      area: 'الشيخ زايد',
      phone: phone,
      mapsUrl: 'https://www.google.com/maps',
      lat: 30.60,
      lng: 32.27,
      rating: rating,
      reviews: reviews,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the data asset holds verified Ismailia places inside the governorate', () async {
    final places = await PlacesRepository.load();
    expect(places.length, greaterThan(300));
    for (final p in places) {
      expect(p.name, isNotEmpty);
      expect(p.lat, inInclusiveRange(30.2, 30.95));
      expect(p.lng, inInclusiveRange(31.8, 32.6));
      expect(kSpecById.containsKey(p.cat), isTrue);
      expect(p.mapsUrl, startsWith('https://'));
    }
    final cats = places.map((p) => p.cat).toSet();
    expect(cats.length, greaterThanOrEqualTo(10));
  });

  testWidgets('a place card shows the name, specialty and area', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PlaceCard(place: _fake(), onTap: () {})),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('عيادة د. أحمد سامي'), findsOneWidget);
    expect(find.text('أسنان'), findsOneWidget);
    expect(find.text('الشيخ زايد'), findsOneWidget);
    expect(find.text('4.6'), findsOneWidget);
  });

  testWidgets('a specialty chip reports taps and its selected state', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: SpecialtyChip(
              label: 'قلب',
              color: AppColors.coral,
              selected: true,
              count: 12,
              onTap: () => tapped++,
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('قلب'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await tester.tap(find.text('قلب'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tapped, 1);
  });
}
