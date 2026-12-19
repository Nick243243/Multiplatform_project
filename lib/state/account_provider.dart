import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/friends_api.dart';
import '../data/local_database.dart';
import '../models/friends.dart';

final friendsApiProvider = Provider((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return FriendsApi(client);
});

final accountProvider = NotifierProvider<Accounts, Account?>(Accounts.new);

class Accounts extends Notifier<Account?> {
  @override
  Account? build() => null;

  Future<void> signIn(String name, String password,
      {required bool register}) async {
    final account = await ref
        .read(friendsApiProvider)
        .authenticate(name, password, register: register);
    if (ref.mounted) state = account;
  }

  void expire(Account account) {
    if (state == account) state = null;
  }

  Future<void> signOut() async {
    final account = state;
    if (account == null) return;
    state = null;
    try {
      await ref.read(friendsApiProvider).logout(account);
    } on ApiFailure {
      // The local token is already gone. The server also enforces expiration.
    }
  }
}

// Tests can inject memory repositories. The app supplies this factory at startup.
final databaseFactoryProvider =
    Provider<LocalDatabase Function(String)?>((ref) => null);
final studyDatabaseProvider = Provider<LocalDatabase?>((ref) {
  final account = ref.watch(accountProvider);
  final factory = ref.watch(databaseFactoryProvider);
  if (factory == null) return null;
  final path =
      account == null ? 'focusquest.db' : 'focusquest-${account.id}.db';
  final database = factory(path);
  ref.onDispose(() => unawaited(database.close()));
  return database;
});
