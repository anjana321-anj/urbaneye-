/// US-60 Civic points and badges.
/// 10 points for each verified report, 5 bonus points when it is resolved;
/// badges unlock at 50, 200 and 500 points. Rejected / fake reports earn 0.
class CivicBadge {
  final String name; // English, shown with tr()
  final int points;
  final String icon; // emoji, works without extra assets

  const CivicBadge(this.name, this.points, this.icon);

  static const List<CivicBadge> all = [
    CivicBadge("Active Citizen", 50, "🥉"),
    CivicBadge("City Guardian", 200, "🥈"),
    CivicBadge("Urban Hero", 500, "🥇"),
  ];

  bool isUnlocked(int userPoints) => userPoints >= points;

  static List<CivicBadge> unlocked(int userPoints) =>
      all.where((b) => b.isUnlocked(userPoints)).toList();

  /// The next badge to unlock, or null when all are unlocked.
  static CivicBadge? next(int userPoints) {
    for (final b in all) {
      if (!b.isUnlocked(userPoints)) return b;
    }
    return null;
  }

  /// 0..1 progress from the previous badge to the next one.
  static double progress(int userPoints) {
    final n = next(userPoints);
    if (n == null) return 1;
    final unlockedList = unlocked(userPoints);
    final from = unlockedList.isEmpty ? 0 : unlockedList.last.points;
    return ((userPoints - from) / (n.points - from)).clamp(0, 1).toDouble();
  }
}
