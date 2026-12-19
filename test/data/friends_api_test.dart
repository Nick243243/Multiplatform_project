@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:multiplatform_project/data/friends_api.dart';
import 'package:multiplatform_project/data/local_database.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/state/account_provider.dart';
import 'package:multiplatform_project/state/focus_session_provider.dart';
import 'package:multiplatform_project/state/friends_provider.dart';
import 'package:multiplatform_project/state/quest_provider.dart';

import 'sqlite_native.dart';

void main() {
  test(
      'real API and local SQLite isolate profiles and retry only the original account',
      () async {
    // Use a private database and advance time in this process only.
    final server = await Process.start('node', [
      '--input-type=module',
      '-e',
      '''
      import {createApi} from './backend/server.mjs';
      let now = Date.UTC(2026, 11, 18);
      const api = createApi({clock: () => now});
      api.listen(0, '127.0.0.1', () => console.log(api.address().port));
      process.stdin.on('data', () => {
        now += 900000;
        console.log('elapsed');
      });
    '''
    ]);
    addTearDown(() => server.kill());
    final lines = StreamIterator(
        server.stdout.transform(utf8.decoder).transform(const LineSplitter()));
    expect(await lines.moveNext().timeout(const Duration(seconds: 8)), isTrue);
    final address = 'http://127.0.0.1:${lines.current}';
    var now = DateTime.utc(2026, 12, 18);
    var dropReply = true;
    final client = http.Client();
    addTearDown(client.close);
    final api = FriendsApi(MockClient((request) async {
      final result = await client.post(request.url,
          headers: request.headers, body: request.body);
      if (request.url.path == '/finish' && dropReply) {
        expect(result.statusCode, 200);
        dropReply = false;
        throw http.ClientException('Lost reply');
      }
      return result;
    }), baseUrl: address);

    final folder =
        await Directory.systemTemp.createTemp('focusquest-accounts-');
    addTearDown(() => folder.delete(recursive: true));
    final app = ProviderContainer.test(overrides: [
      databaseFactoryProvider.overrideWithValue((path) =>
          LocalDatabase(factory: testFactory, path: '${folder.path}/$path')),
      friendsApiProvider.overrideWithValue(api),
      clockProvider.overrideWithValue(() => now),
    ]);
    final auth = app.read(accountProvider.notifier);
    final pass = newRecordId();
    const guest = Quest(
        id: 'guest',
        title: 'Guest title',
        subject: 'Physics',
        difficulty: Difficulty.easy,
        minutes: 15);
    const private = Quest(
        id: 'personal',
        title: 'Private title',
        subject: 'History',
        difficulty: Difficulty.medium,
        minutes: 15);
    await app.read(questProvider.future);
    await app.read(questProvider.notifier).save(guest);

    final other =
        await api.authenticate('juniper', newRecordId(), register: true);
    await auth.signIn('willow', pass, register: true);
    expect(await app.read(questProvider.future), isEmpty);
    await app.read(questProvider.notifier).save(private);
    await app.read(friendsProvider.notifier).change('invite', other.name);
    await api.change(other, 'accept', 'willow');
    await app.read(focusSessionProvider.future);
    final timer = app.read(focusSessionProvider.notifier);
    await timer.start(private, now);
    expect(app.read(focusSessionProvider).requireValue.active!.ranked, isTrue);
    server.stdin.writeln('advance');
    expect(await lines.moveNext(), isTrue);
    expect(lines.current, 'elapsed');
    now = now.add(const Duration(minutes: 15));
    await timer.reconcile(now);
    await app.read(friendsProvider.notifier).refresh();
    expect(app.read(friendsProvider).pending, 1);
    expect((await api.board(other)).ranking.first.xp, 30);

    await auth.signOut();
    expect((await app.read(questProvider.future)).single.id, guest.id);
    expect((await app.read(focusSessionProvider.future)).history, isEmpty);
    await auth.signIn('maple', newRecordId(), register: true);
    await app.read(friendsProvider.notifier).refresh();
    expect(app.read(friendsProvider).board!.ranking.single.xp, 0);
    expect(await app.read(questProvider.future), isEmpty);
    expect(await app.read(sessionRepositoryProvider).pending(), isEmpty);
    await auth.signOut();
    await auth.signIn('willow', pass, register: false);
    expect((await app.read(questProvider.future)).single.id, private.id);
    expect((await app.read(sessionRepositoryProvider).pending()).length, 1);
    await app.read(friendsProvider.notifier).refresh();
    expect(app.read(friendsProvider).pending, 0);
    expect(await app.read(sessionRepositoryProvider).pending(), isEmpty);
    expect((await api.board(other)).ranking.first.xp, 30);
    await lines.cancel();
  });
}
