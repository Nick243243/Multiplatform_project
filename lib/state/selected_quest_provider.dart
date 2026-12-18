import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'account_provider.dart';

final selectedQuestProvider =
    NotifierProvider<SelectedQuest, String?>(SelectedQuest.new);

class SelectedQuest extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(accountProvider);
    return null;
  }

  void select(String? id) => state = id;
}
