import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/location/location_riverpod.dart';
import 'package:nuliga_app/services/location/location_service.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';

class FakeLocationService extends LocationService {
  final locations = <LocationQuery>[];
  final mapsLinks = <LocationQuery>[];

  @override
  Future<String> getLocation(FutureMatch match) async {
    locations.add(locationQueryForMatch(match));
    return 'address for ${match.locationUrl}';
  }

  @override
  Future<String> getLocationMapsLink(FutureMatch match) async {
    mapsLinks.add(locationQueryForMatch(match));
    return 'maps link for ${match.locationUrl}';
  }
}

FutureMatch match(String url) => FutureMatch(
  time: DateTime(2026, 1, 1),
  homeTeam: 'home',
  opponentTeam: 'away',
  locationUrl: url,
);

void main() {
  test('caches both service methods by immutable match values', () async {
    final service = FakeLocationService();
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final original = match('first');
    final query = locationQueryForMatch(original);
    expect(
      await container.read(locationForMatchProvider(query).future),
      'address for first',
    );
    expect(
      await container.read(locationMapsLinkForMatchProvider(query).future),
      'maps link for first',
    );
    await container.read(
      locationForMatchProvider(locationQueryForMatch(match('first'))).future,
    );
    await container.read(
      locationMapsLinkForMatchProvider(
        locationQueryForMatch(match('first')),
      ).future,
    );
    expect(service.locations, [query]);
    expect(service.mapsLinks, [query]);

    original.locationUrl = 'second';
    final changed = locationQueryForMatch(original);
    expect(
      await container.read(locationForMatchProvider(changed).future),
      'address for second',
    );
    expect(
      await container.read(locationMapsLinkForMatchProvider(changed).future),
      'maps link for second',
    );
    expect(service.locations, [query, changed]);
    expect(service.mapsLinks, [query, changed]);
    expect(
      await container.read(locationForMatchProvider(query).future),
      'address for first',
    );
    expect(service.locations, hasLength(2));
  });

  test('preserves empty-location behavior of the service', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final query = locationQueryForMatch(match(''));
    expect(await container.read(locationForMatchProvider(query).future), '');
    expect(
      await container.read(locationMapsLinkForMatchProvider(query).future),
      '',
    );
  });

  testWidgets('both location caches expire after two minutes', (tester) async {
    final service = FakeLocationService();
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    final query = locationQueryForMatch(match('url'));

    Future<void> readBoth() async {
      await container.read(locationForMatchProvider(query).future);
      await container.read(locationMapsLinkForMatchProvider(query).future);
    }

    await readBoth();
    await tester.pump(const Duration(minutes: 1, seconds: 59));
    await readBoth();
    expect(service.locations, hasLength(1));
    expect(service.mapsLinks, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    await readBoth();
    expect(service.locations, hasLength(2));
    expect(service.mapsLinks, hasLength(2));
    container.dispose();
  });
}
