import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/data/session_repository.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/models/study_session.dart';
import 'package:multiplatform_project/state/focus_session_provider.dart';

class LostResponseRepository extends MemorySessionRepository {
  bool first = true;

  @override
  Future<SessionResult> finish(SessionResult result) async {
    final saved = await super.finish(result);
    if (first) {
      first = false;
      throw StateError('Lost response');
    }
    return saved;
  }
}

void main() {
  const quest = Quest(
      id: 'q1',
      title: 'Rocks',
      subject: 'Geology',
      difficulty: Difficulty.hard,
      minutes: 15);
  final start = DateTime.utc(2026, 12, 18, 8);
  final deadline = start.add(const Duration(minutes: 15));

  Future<ProviderContainer> setup(SessionRepository repository) async {
    final container = ProviderContainer.test(overrides: [
      clockProvider.overrideWithValue(() => start),
      sessionRepositoryProvider.overrideWithValue(repository),
    ]);
    await container.read(focusSessionProvider.future);
    return container;
  }

  test(
      'restores active session, gives deadline priority, ignores duplicate and stale events',
      () async {
    final repository = SessionRepository();
    final container = await setup(repository);
    final owner = container.read(focusSessionProvider.notifier);
    await owner.start(quest, start);
    final id = (await repository.loadActive())!.id;
    container.invalidate(focusSessionProvider);
    final restored = await container.read(focusSessionProvider.future);
    expect(restored.active!.id, id);
    final recovered = container.read(focusSessionProvider.notifier);
    await recovered.reconcile(start.add(const Duration(minutes: 5)));
    expect(await repository.loadHistory(), isEmpty);
    await Future.wait([
      recovered.reconcile(deadline, giveUpId: id),
      recovered.reconcile(deadline)
    ]);
    final saved = (await repository.loadHistory()).single;
    expect(saved.xp, 45);
    expect(saved.status, SessionStatus.completed);
    await recovered.start(quest, deadline);
    await recovered.reconcile(deadline, giveUpId: id);
    expect((await repository.loadActive())!.id, isNot(id));
  });

  test(
      'retry a cancellation after a lost response without replacing it with completion',
      () async {
    final repository = LostResponseRepository();
    final container = await setup(repository);
    final owner = container.read(focusSessionProvider.notifier);
    await owner.start(quest, start);
    final id = (await repository.loadActive())!.id;
    await owner.reconcile(start.add(const Duration(minutes: 2)), giveUpId: id);
    expect(
        container.read(focusSessionProvider).requireValue.pending, isNotNull);
    await owner.reconcile(deadline);
    await Future.wait([owner.retry(), owner.retry()]);
    final saved = (await repository.loadHistory()).single;
    expect(saved.xp, 0);
    expect(saved.status, SessionStatus.failed);
    expect(container.read(focusSessionProvider).requireValue.history, [saved]);
  });
}
