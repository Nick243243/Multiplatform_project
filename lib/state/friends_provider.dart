import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/friends_api.dart';
import '../models/friends.dart';
import 'account_provider.dart';
import 'focus_session_provider.dart';

final friendsProvider = NotifierProvider<Friends, FriendsState>(Friends.new);

class FriendsState {
  const FriendsState(
      {this.board, this.loading = false, this.error, this.pending = 0});

  final FriendsBoard? board;
  final bool loading;
  final String? error;
  final int pending;
}

class Friends extends Notifier<FriendsState> {
  bool _refreshAgain = false;

  @override
  FriendsState build() {
    ref.watch(accountProvider);
    _refreshAgain = false;
    return const FriendsState();
  }

  Future<void> refresh() => _update();

  Future<void> change(String action, String name) =>
      _update(action: action, name: name);

  Future<void> _update({String? action, String? name}) async {
    final account = ref.read(accountProvider);
    if (account == null) return;
    if (state.loading) {
      if (action == null) _refreshAgain = true;
      return;
    }
    bool current() => ref.mounted && ref.read(accountProvider) == account;
    final api = ref.read(friendsApiProvider);
    final repository = ref.read(sessionRepositoryProvider);
    var pending = state.pending;
    state = FriendsState(board: state.board, loading: true, pending: pending);
    try {
      if (action != null) {
        final board = await api.change(account, action, name!);
        if (current()) state = FriendsState(board: board, pending: pending);
        return;
      }

      final queue = await repository.pending();
      pending = queue.length;
      String? warning;
      for (final result in queue) {
        if (!current()) return;
        try {
          await api.finish(account, result);
        } on ApiFailure catch (error) {
          if (error.status == 409) {
            warning = error.message;
            continue;
          }
          if (error.status != 404 && error.status != 422) rethrow;
          warning = 'The server rejected a session. Its personal XP is saved.';
        }
        if (!current()) return;
        await repository.acknowledge(result.session.id);
        pending--;
      }
      if (!current()) return;
      final board = await api.board(account);
      if (current()) {
        state = FriendsState(board: board, error: warning, pending: pending);
      }
    } catch (error) {
      if (!current()) return;
      if (error is ApiFailure && error.status == 401) {
        ref.read(accountProvider.notifier).expire(account);
        return;
      }
      state = FriendsState(
        error: error is ApiFailure ? error.message : 'Could not load Friends.',
        pending: pending,
        board: state.board,
      );
    } finally {
      if (current() && _refreshAgain) {
        _refreshAgain = false;
        unawaited(refresh());
      }
    }
  }
}
