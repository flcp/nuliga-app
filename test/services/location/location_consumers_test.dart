import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/dashboard/next-matches/next_matches_location_indicator.dart';
import 'package:nuliga_app/pages/next-match/next_match_info.dart';
import 'package:nuliga_app/services/location/location_riverpod.dart';
import 'package:nuliga_app/services/location/location_service.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';

class FakeLocationService extends LocationService {
  final locationCalls = <LocationQuery>[];
  final mapsCalls = <LocationQuery>[];
  final locationRequests = <Completer<String>>[];
  final mapsRequests = <Completer<String>>[];

  @override
  Future<String> getLocation(FutureMatch match) {
    locationCalls.add(locationQueryForMatch(match));
    final request = Completer<String>();
    locationRequests.add(request);
    return request.future;
  }

  @override
  Future<String> getLocationMapsLink(FutureMatch match) {
    mapsCalls.add(locationQueryForMatch(match));
    final request = Completer<String>();
    mapsRequests.add(request);
    return request.future;
  }
}

FutureMatch match() => FutureMatch(
  time: DateTime(2026, 1, 1),
  homeTeam: 'Home',
  opponentTeam: 'Away',
  locationUrl: 'first',
);

Widget views(FutureMatch match, {String teamName = 'Away'}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Column(
      children: [
        NextMatchInfo(match: match, teamName: teamName),
        NextMatchesLocationIndicatorButton(
          match: match,
          homeTeamName: teamName,
        ),
        NextMatchesLocationIndicatorButton(
          match: match,
          homeTeamName: teamName,
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets(
    'locations are reused on rebuild and update when a match changes',
    (tester) async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      final game = match();
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: views(game)),
      );
      expect(service.locationCalls, hasLength(1));
      expect(service.mapsCalls, hasLength(1));
      service.locationRequests[0].complete('First Hall 12345 City');
      service.mapsRequests[0].complete('https://maps.google.com/?q=first');
      await tester.pumpAndSettle();
      expect(find.textContaining('First Hall'), findsOneWidget);
      expect(find.byIcon(Icons.directions), findsNWidgets(3));
      expect(find.text('Nuliga'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: views(game)),
      );
      expect(service.locationCalls, hasLength(1));
      expect(service.mapsCalls, hasLength(1));
      game.locationUrl = 'second';
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: views(game)),
      );
      expect(service.locationCalls.last.locationUrl, 'second');
      expect(service.mapsCalls.last.locationUrl, 'second');
      service.locationRequests[1].complete('Second Hall 12345 City');
      service.mapsRequests[1].complete('');
      await tester.pumpAndSettle();
      expect(find.textContaining('Second Hall'), findsOneWidget);
      expect(find.byIcon(Icons.directions_car), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    },
  );

  testWidgets(
    'reports lookup errors and does not request maps for home games',
    (tester) async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        retry: (retryCount, error) => null,
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      final game = match();
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: views(game)),
      );
      service.locationRequests[0].completeError(StateError('location failed'));
      service.mapsRequests[0].completeError(StateError('maps failed'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load location.'), findsOneWidget);
      expect(find.byTooltip('Could not load location.'), findsNWidgets(2));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: views(game, teamName: 'Home'),
        ),
      );
      expect(find.byIcon(Icons.home), findsNWidgets(2));
      expect(service.mapsCalls, hasLength(1));
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    },
  );
}
