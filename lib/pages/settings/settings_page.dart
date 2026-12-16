import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/settings/localization_dropdown_menu.dart';
import 'package:nuliga_app/pages/settings/settings_group.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'club_edit_dialog.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final teams = ref.watch(followedTeamsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(localization.settings),
      ),
      body: ListView(
            padding: const EdgeInsets.all(Constants.pagePadding),
            children: [
              SettingsGroup(
                title: localization.followedClubs,
                children: [
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    onReorder: (oldIndex, newIndex) {
                      ref.read(followedTeamsProvider.notifier).reorderClub(oldIndex, newIndex);
                    },
                    children: List.generate(teams.length, (
                      index,
                    ) {
                      final club = teams[index];
                      return Dismissible(
                        direction: DismissDirection.endToStart,
                        key: Key(club.name + club.rankingTableUrl),
                        onDismissed: (_) {
                          ref.read(followedTeamsProvider.notifier).removeClub(index);
                        },
                        background: Padding(
                          padding: const EdgeInsets.all(
                            Constants.bigCardPadding,
                          ),
                          child: Align(
                            alignment: AlignmentGeometry.centerRight,
                            child: Icon(
                              Icons.delete,
                              color: Colors.red.withAlpha(200),
                            ),
                          ),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final result = await Navigator.push<dynamic>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ClubEditPage(club: club),
                              ),
                            );
                            if (!context.mounted) return;
                            if (result != null) {
                              if (ref.read(followedTeamsProvider).indexed
                                  .where((tuple) => tuple.$1 != index)
                                  .any(
                                    (tuple) =>
                                        tuple.$2.name == result.name &&
                                        tuple.$2.rankingTableUrl ==
                                            result.rankingTableUrl,
                                  )) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        localization
                                            .clubAlreadyExistsUpdateCancelled,
                                      ),
                                    ),
                                  );
                                }

                                return;
                              }

                              ref.read(followedTeamsProvider.notifier).updateClub(index, result);
                            }
                          },
                          child: ListTile(
                            leading: ReorderableDragStartListener(
                              index: index,
                              child: const Icon(Icons.drag_handle),
                            ),
                            subtitle: Text(club.shortName),
                            title: Text(club.name),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push<dynamic>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ClubEditPage(),
                        ),
                      );
                      if (!context.mounted) return;
                      if (result != null) {
                        if (ref.read(followedTeamsProvider).any(
                          (club) =>
                              club.name == result.name &&
                              club.rankingTableUrl == result.rankingTableUrl,
                        )) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(localization.clubAlreadyExists),
                              ),
                            );
                          }
                          return;
                        }
                        ref.read(followedTeamsProvider.notifier).addClub(result);
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: Text(localization.addClub),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsGroup(
                title: localization.language,
                children: [LocalizationDropdownMenu()],
              ),
            ],
      ),
    );
  }
}
