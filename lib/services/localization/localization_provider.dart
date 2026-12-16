import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('de');

  void setLocale(Locale locale) {
    if (!AppLocalizations.supportedLocales.contains(locale)) {
      developer.log(
        "Locale ${locale.toString()} is not supported.",
        name: "LocaleNotifier.setLocale",
      );
      return;
    }

    developer.log(
      'Setting locale to ${locale.toString()}',
      name: "LocaleNotifier.setLocale",
    );
    state = locale;
  }
}
