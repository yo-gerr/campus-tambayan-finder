import 'package:flutter_test/flutter_test.dart';

import 'package:kumus_tambay/features/places/places_repository.dart';
import 'package:kumus_tambay/features/places/sample_places_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the bundled fictional sample places', () async {
    final places = await SamplePlacesRepository().loadPlaces();

    expect(places, hasLength(5));
    expect(places.first.name, 'Dons Coffeelicious');
    expect(places.every((place) => place.id.startsWith('sample-')), isTrue);
    expect(places.every((place) => place.coordinates != null), isTrue);
    expect(places.every((place) => place.locationVerified), isTrue);
  });

  test('serves the bundled listings as the seed snapshot', () async {
    final snapshot = await SamplePlacesRepository().watchPlaces().first;

    expect(snapshot.source, PlacesDataSource.bundledSeed);
    expect(snapshot.places, hasLength(5));
    expect(snapshot.isOfflineFallback, isFalse);
  });
}
