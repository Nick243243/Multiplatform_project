import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:multiplatform_project/data/friends_api.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/state/account_provider.dart';
import 'package:multiplatform_project/state/focus_session_provider.dart';
import 'package:multiplatform_project/state/friends_provider.dart';

void main() {
  const quest = Quest(
      id: 'q1',
      title: 'Private topic',
      subject: 'History',
      difficulty: Difficulty.medium,
      minutes: 15);
  final now = DateTime.utc(2026, 12, 18);

  Future<ProviderContainer> setup(MockClientHandler handler) async {
    final api = FriendsApi(MockClient((request) async {
      if (request.url.path == '/login') {
        return http.Response(
            jsonEncode(
                {'id': newRecordId(), 'name': 'hazel', 'token': newRecordId()}),
            200);
      }
      return handler(request);
    }));
    final container = ProviderContainer.test(overrides: [
      clockProvider.overrideWithValue(() => now),
      friendsApiProvider.overrideWithValue(api),
    ]);
    await container
        .read(accountProvider.notifier)
        .signIn('hazel', newRecordId(), register: false);
    await container.read(focusSessionProvider.future);
    return container;
  }

  test('unreachable server still allows a personal completion', () async {
    final container = await setup((request) async {
      expect(request.url.path, '/start');
      expect((jsonDecode(request.body) as Map).keys,
          unorderedEquals(['id', 'minutes', 'difficulty']));
      throw http.ClientException('Offline');
    });
    final owner = container.read(focusSessionProvider.notifier);
    await owner.start(quest, now);
    final active = container.read(focusSessionProvider).requireValue.active!;
    expect(active.ranked, isFalse);
    await owner.reconcile(active.deadline);
    expect(container.read(focusSessionProvider).requireValue.history.single.xp,
        30);
    expect(await container.read(sessionRepositoryProvider).pending(), isEmpty);
  });

  test('expired credentials clear the online identity and cached board',
      () async {
    final container = await setup((_) async => http.Response('{}', 401));
    await container.read(friendsProvider.notifier).refresh();
    expect(container.read(accountProvider), isNull);
    expect(container.read(friendsProvider).board, isNull);
  });

  test('an old response cannot repopulate Friends after logout', () async {
    final response = Completer<http.Response>();
    final started = Completer<void>();
    final container = await setup((request) async {
      if (request.url.path == '/logout') return http.Response('{}', 200);
      started.complete();
      return response.future;
    });
    final load = container.read(friendsProvider.notifier).refresh();
    await started.future;
    await container.read(accountProvider.notifier).signOut();
    response.complete(http.Response(
        '{"ranking":[{"name":"hazel","xp":99}],"incoming":[],"outgoing":[],"blocked":[]}',
        200));
    await load;
    expect(container.read(friendsProvider).board, isNull);
  });
}
