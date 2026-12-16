import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/main.dart';
import 'package:nuliga_app/pages/settings/localization_dropdown_menu.dart';
import 'package:nuliga_app/pages/settings/settings_page.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'package:nuliga_app/services/localization/localization_provider.dart';
import 'package:nuliga_app/services/shared/date.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to German and rejects unsupported locales', () {
    final container = ProviderContainer();
    expect(container.read(localeProvider), const Locale('de'));

    container.read(localeProvider.notifier).setLocale(const Locale('en'));
    container.read(localeProvider.notifier).setLocale(const Locale('fr'));
    expect(container.read(localeProvider), const Locale('en'));
    container.dispose();
  });

  testWidgets('changing language updates app text and date formatting', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'followed_clubs': '[]'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        followedTeamsPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NeoligaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();

    final date = DateTime(2026, 1, 1);
    String formattedDate() => tester
        .element(find.byType(SettingsPage))
        .getDate()
        .getLongDateString(date);
    expect(formattedDate(), Date(locale: 'de').getLongDateString(date));

    await tester.tap(find.byType(LocalizationDropdownMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Englisch').last);
    await tester.pumpAndSettle();

    expect(container.read(localeProvider), const Locale('en'));
    expect(find.text('Settings'), findsOneWidget);
    expect(formattedDate(), Date(locale: 'en').getLongDateString(date));

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
