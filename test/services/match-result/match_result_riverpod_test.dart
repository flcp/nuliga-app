import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/match-result/match_result_riverpod.dart';
import 'package:nuliga_app/services/match-result/match_result_service.dart';
import 'package:nuliga_app/services/match-result/model/match_result_detail.dart';

class FakeMatchResultService extends MatchResultService {
  final calls = <String>[];
  final requests = <Completer<MatchResultDetail>>[];

  @override
  Future<MatchResultDetail> getMatchResultDetails(String resultDetailUrl) {
    calls.add(resultDetailUrl);
    final request = Completer<MatchResultDetail>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  test('shares requests by URL and keeps different URLs separate', () async {
    final service = FakeMatchResultService();
    final container = ProviderContainer(
      overrides: [matchResultServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final first = container.read(matchResultDetailsProvider('first').future);
    final repeated = container.read(matchResultDetailsProvider('first').future);
    final other = container.read(matchResultDetailsProvider('other').future);
    expect(service.calls, ['first', 'other']);

    final firstResult = MatchResultDetail(gameResults: []);
    final otherResult = MatchResultDetail(gameResults: []);
    service.requests[0].complete(firstResult);
    service.requests[1].complete(otherResult);
    expect(await first, same(firstResult));
    expect(await repeated, same(firstResult));
    expect(await other, same(otherResult));
    expect(
      await container.read(matchResultDetailsProvider('first').future),
      same(firstResult),
    );
    expect(service.calls, hasLength(2));
  });

  test('exposes failures and supports explicit invalidation', () async {
    final service = FakeMatchResultService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [matchResultServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final request = container.read(matchResultDetailsProvider('url').future);
    final expectation = expectLater(request, throwsStateError);
    service.requests[0].completeError(StateError('failed'));
    await expectation;

    container.invalidate(matchResultDetailsProvider('url'));
    final retried = container.read(matchResultDetailsProvider('url').future);
    final result = MatchResultDetail(gameResults: []);
    service.requests[1].complete(result);
    expect(await retried, same(result));
    expect(service.calls, ['url', 'url']);
  });

  testWidgets('expires successful results after two minutes', (tester) async {
    final service = FakeMatchResultService();
    final container = ProviderContainer(
      overrides: [matchResultServiceProvider.overrideWithValue(service)],
    );
    final request = container.read(matchResultDetailsProvider('url').future);
    service.requests[0].complete(MatchResultDetail(gameResults: []));
    await request;

    await tester.pump(const Duration(minutes: 1, seconds: 59));
    await container.read(matchResultDetailsProvider('url').future);
    expect(service.calls, ['url']);

    await tester.pump(const Duration(seconds: 1));
    final refreshed = container.read(matchResultDetailsProvider('url').future);
    expect(service.calls, ['url', 'url']);
    service.requests[1].complete(MatchResultDetail(gameResults: []));
    await refreshed;
    container.dispose();
  });
}
