import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';

final followedTeamsPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('Followed teams preferences were not initialized'),
);

final followedTeamsProvider =
    NotifierProvider<FollowedTeamsNotifier, List<FollowedClub>>(
      FollowedTeamsNotifier.new,
    );

class FollowedTeamsNotifier extends Notifier<List<FollowedClub>> {
  static const String _storageKey = 'followed_clubs';

  @override
  List<FollowedClub> build() {
    final jsonString = ref.watch(followedTeamsPreferencesProvider).getString(
      _storageKey,
    );
    if (jsonString != null) {
      try {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return List.unmodifiable(decoded
            .map((item) => FollowedClub.fromJson(item as Map<String, dynamic>))
            .toList());
      } catch (e) {
        developer.log('Error loading followed clubs: $e');
      }
    }

    final defaults = List<FollowedClub>.unmodifiable(navigationItems);
    unawaited(_saveToStorage(defaults).catchError((Object error, StackTrace stack) {
      developer.log('Error saving default followed clubs', error: error, stackTrace: stack);
    }));
    return defaults;
  }

  Future<void> _saveToStorage(List<FollowedClub> teams) async {
    final jsonString = jsonEncode(
      teams.map((c) => c.toJson()).toList(),
    );
    await ref.read(followedTeamsPreferencesProvider).setString(_storageKey, jsonString);
  }

  Future<void> addClub(FollowedClub club) async {
    state = List.unmodifiable([...state, club]);
    await _saveToStorage(state);
  }

  Future<void> removeClub(int index) async {
    state = List.unmodifiable([...state]..removeAt(index));
    await _saveToStorage(state);
  }

  Future<void> updateClub(int index, FollowedClub club) async {
    state = List.unmodifiable([
      for (int i = 0; i < state.length; i++)
        if (i == index) club else state[i],
    ]);
    await _saveToStorage(state);
  }

  Future<void> reorderClub(int oldIndex, int newIndex) async {
    final teams = [...state];
    final item = teams.removeAt(oldIndex);
    final adjustedIndex = oldIndex < newIndex ? newIndex - 1 : newIndex;
    teams.insert(adjustedIndex, item);
    state = List.unmodifiable(teams);
    await _saveToStorage(state);
  }
}

final navigationItems = [
  FollowedClub(
    name: "SSC Karlsruhe",
    shortName: "SSC I",
    rankingTableUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?championship=NB+25%2F26&group=35307",
    matchesUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?displayTyp=gesamt&displayDetail=meetings&championship=NB+25%2F26&group=35307",
  ),
  FollowedClub(
    name: "SSC Karlsruhe II",
    shortName: "SSC II",
    rankingTableUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?championship=NB+25%2F26&group=35309",
    matchesUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?displayTyp=gesamt&displayDetail=meetings&championship=NB+25%2F26&group=35309",
  ),
  FollowedClub(
    name: "SSC Karlsruhe III",
    shortName: "SSC III",
    rankingTableUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?championship=NB+25%2F26&group=35309",
    matchesUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?displayTyp=gesamt&displayDetail=meetings&championship=NB+25%2F26&group=35309",
  ),
  FollowedClub(
    name: "SSC Karlsruhe IV",
    shortName: "SSC IV",
    rankingTableUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?championship=NB+25%2F26&group=35328",
    matchesUrl:
        "https://bwbv-badminton.liga.nu/cgi-bin/WebObjects/nuLigaBADDE.woa/wa/groupPage?displayTyp=gesamt&displayDetail=meetings&championship=NB+25%2F26&group=35328",
  ),
];
