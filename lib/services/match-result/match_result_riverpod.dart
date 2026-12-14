import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/match-result/match_result_service.dart';
import 'package:nuliga_app/services/match-result/model/match_result_detail.dart';

final matchResultServiceProvider = Provider<MatchResultService>(
  (ref) => MatchResultService(),
);

final matchResultDetailsProvider = FutureProvider.family<MatchResultDetail, String>((
  ref,
  resultDetailUrl,
) async {
  final service = ref.watch(matchResultServiceProvider);
  final result = await service.getMatchResultDetails(resultDetailUrl);
  if (ref.mounted) {
    final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return result;
});
