import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_tambayan_finder/app/app_copy.dart';
import 'package:campus_tambayan_finder/features/places/place.dart';
import 'package:campus_tambayan_finder/features/places/place_filters.dart';
import 'package:campus_tambayan_finder/features/places/places_explore_screen.dart';

void main() {
  const samplePlace = Place(
    id: 'sample-dons-coffeelicious',
    name: 'Dons Coffeelicious',
    category: 'coffee',
    area: 'Maysan Road',
    descriptionEn: 'Food & Beverage',
    descriptionTl: 'Pagkain at Kape',
    priceMin: 50,
    priceMax: 200,
    setting: 'indoor',
    amenities: ['wifi'],
    activities: ['study'],
  );

  testWidgets('opens interactive spotlight tour when help button is tapped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlacesExploreScreen(
            places: const [samplePlace],
            copy: const AppCopy(AppLanguage.english),
            filters: const PlaceFilters(),
            campus: 'plv',
            usingOfflineCopy: false,
            usingSavedCopy: false,
            onMenu: () {},
            onCampusChanged: (_) {},
            onFiltersPressed: () {},
            onClearFilters: () {},
            onPlaceSelected: (_) {},
            onMapPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Help button
    expect(find.byKey(const Key('explore-help-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('explore-help-button')));
    await tester.pumpAndSettle();

    // Step 1: Starting Near Campus
    expect(find.byKey(const Key('spotlight-tooltip-card')), findsOneWidget);
    expect(find.text('Starting Near Campus'), findsOneWidget);

    // Tap Next -> Step 2: Smart Filters
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.text('Smart Filters'), findsOneWidget);

    // Tap Next -> Step 3: Place Cards & Refresh
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.text('Place Cards & Refresh'), findsOneWidget);

    // Tap Next -> Step 4: Anonymous Mood Check-in
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.text('Anonymous Mood Check-in'), findsOneWidget);

    // Tap Got it -> Tour completes and overlay closes
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('spotlight-tooltip-card')), findsNothing);
  });
}
