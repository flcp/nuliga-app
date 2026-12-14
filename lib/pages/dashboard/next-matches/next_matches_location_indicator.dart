import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';
import 'package:nuliga_app/services/location/location_riverpod.dart';
import 'package:nuliga_app/services/shared/http_urls.dart';

class NextMatchesLocationIndicatorButton extends ConsumerWidget {
  final FutureMatch match;
  final String homeTeamName;
  final Color? color;

  const NextMatchesLocationIndicatorButton({
    required this.match,
    super.key,
    required this.homeTeamName,
    this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;

    if (match.homeTeam == homeTeamName) {
      return Icon(Icons.home, color: color);
    }

    final mapsLink = ref.watch(
      locationMapsLinkForMatchProvider(locationQueryForMatch(match)),
    );
    return mapsLink.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => Tooltip(
        message: AppLocalizations.of(context)!.locationError,
        child: Icon(Icons.error_outline, color: color),
      ),
      data: (locationMapsLink) {
        if (locationMapsLink.isEmpty || !locationMapsLink.startsWith("http")) {
          return Icon(Icons.directions_car, color: color);
        }

        if (!HttpUrls.isUrlValid(locationMapsLink)) {
          return SizedBox.shrink();
        }

        return InkWell(
          onTap: () async {
            await HttpUrls.openUrl(locationMapsLink);
          },
          borderRadius: BorderRadius.circular(16.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.directions,
                size: 30.0,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        );
      },
    );
  }
}
