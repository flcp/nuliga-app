import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/settings/settings_page.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/localization/localization_provider.dart';
import 'package:provider/provider.dart' as legacy;
import 'package:shared_preferences/shared_preferences.dart';

FollowedClub team(String name) => FollowedClub(
  name: name,
  shortName: name,
  rankingTableUrl: 'ranking-$name',
  matchesUrl: 'matches-$name',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and persists defaults for missing or invalid data', () async {
    for (final initialValue in [null, 'invalid json']) {
      SharedPreferences.setMockInitialValues(
        initialValue == null ? {} : {'followed_clubs': initialValue},
      );
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          followedTeamsPreferencesProvider.overrideWithValue(preferences),
        ],
      );

      expect(
        container.read(followedTeamsProvider).map((club) => club.toJson()),
        navigationItems.map((club) => club.toJson()),
      );
      expect(
        jsonDecode(preferences.getString('followed_clubs')!),
        navigationItems.map((club) => club.toJson()).toList(),
      );
      container.dispose();
    }
  });

  test('mutations notify listeners and survive reloading', () async {
    SharedPreferences.setMockInitialValues({'followed_clubs': '[]'});
    final preferences = await SharedPreferences.getInstance();
    ProviderContainer createContainer() => ProviderContainer(
      overrides: [
        followedTeamsPreferencesProvider.overrideWithValue(preferences),
      ],
    );

    final container = createContainer();
    final updates = <List<String>>[];
    final subscription = container.listen(
      followedTeamsProvider,
      (previous, next) => updates.add(next.map((club) => club.name).toList()),
    );
    final notifier = container.read(followedTeamsProvider.notifier);
    await notifier.addClub(team('A'));
    await notifier.addClub(team('B'));
    await notifier.addClub(team('C'));
    await notifier.reorderClub(0, 3);
    await notifier.reorderClub(2, 0);
    await notifier.updateClub(1, team('Updated'));
    await notifier.removeClub(0);

    expect(updates, [
      ['A'],
      ['A', 'B'],
      ['A', 'B', 'C'],
      ['B', 'C', 'A'],
      ['A', 'B', 'C'],
      ['A', 'Updated', 'C'],
      ['Updated', 'C'],
    ]);

    subscription.close();
    container.dispose();
    final reloaded = createContainer();
    expect(reloaded.read(followedTeamsProvider).map((club) => club.toJson()), [
      team('Updated').toJson(),
      team('C').toJson(),
    ]);
    reloaded.dispose();
  });

  testWidgets('settings displays and removes followed teams', (tester) async {
    SharedPreferences.setMockInitialValues({
      'followed_clubs': jsonEncode([
        team('First').toJson(),
        team('Second').toJson(),
      ]),
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        followedTeamsPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: legacy.ChangeNotifierProvider(
          create: (_) => LocalizationProvider(),
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SettingsPage(),
          ),
        ),
      ),
    );
    expect(find.text('First'), findsNWidgets(2));
    expect(find.text('Second'), findsNWidgets(2));

    await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(container.read(followedTeamsProvider).single.name, 'Second');
    expect(jsonDecode(preferences.getString('followed_clubs')!), [
      team('Second').toJson(),
    ]);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
