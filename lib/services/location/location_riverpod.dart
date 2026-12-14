import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/location/location_service.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';

typedef LocationQuery = ({
  DateTime time,
  String homeTeam,
  String opponentTeam,
  String locationUrl,
});

LocationQuery locationQueryForMatch(FutureMatch match) => (
  time: match.time,
  homeTeam: match.homeTeam,
  opponentTeam: match.opponentTeam,
  locationUrl: match.locationUrl,
);

FutureMatch _matchForQuery(LocationQuery query) => FutureMatch(
  time: query.time,
  homeTeam: query.homeTeam,
  opponentTeam: query.opponentTeam,
  locationUrl: query.locationUrl,
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final locationForMatchProvider = FutureProvider.family<String, LocationQuery>((
  ref,
  query,
) {
  final service = ref.watch(locationServiceProvider);
  return _expireAfterTwoMinutes(ref, service.getLocation(_matchForQuery(query)));
});

final locationMapsLinkForMatchProvider =
    FutureProvider.family<String, LocationQuery>((ref, query) {
      final service = ref.watch(locationServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getLocationMapsLink(_matchForQuery(query)),
      );
    });

Future<T> _expireAfterTwoMinutes<T>(Ref ref, Future<T> request) async {
  final result = await request;
  if (ref.mounted) {
    final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return result;
}
