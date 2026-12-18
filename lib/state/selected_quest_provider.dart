import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedQuestProvider =
    NotifierProvider<SelectedQuest, String?>(SelectedQuest.new);

class SelectedQuest extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;
}
