class Account {
  const Account({required this.id, required this.name, required this.token});
  final String id;
  final String name;
  final String token;
}

class Ranking {
  const Ranking(this.name, this.xp);
  final String name;
  final int xp;
}

class FriendsBoard {
  const FriendsBoard(
      {required this.ranking,
      required this.incoming,
      required this.outgoing,
      required this.blocked});

  final List<Ranking> ranking;
  final List<String> incoming;
  final List<String> outgoing;
  final List<String> blocked;

  factory FriendsBoard.fromJson(Map<String, dynamic> data) {
    final ranking = (data['ranking'] as List)
        .map((entry) => Ranking(entry['name'] as String, entry['xp'] as int));
    return FriendsBoard(
      ranking: List.unmodifiable(ranking),
      incoming: List<String>.unmodifiable(data['incoming'] as List),
      outgoing: List<String>.unmodifiable(data['outgoing'] as List),
      blocked: List<String>.unmodifiable(data['blocked'] as List),
    );
  }
}
