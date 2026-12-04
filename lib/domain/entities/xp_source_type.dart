/// Asal sebuah baris di ledger `xp_events` (PRD 7.8).
///
/// `code` adalah nilai yang disimpan di database.
enum XpSourceType {
  activity('activity'),
  quest('quest'),
  achievement('achievement'),
  finance('finance'),
  financeSavings('finance_savings'),
  streak('streak'),
  weeklyChallenge('weekly_challenge');

  const XpSourceType(this.code);

  final String code;

  static XpSourceType fromCode(String code) =>
      XpSourceType.values.firstWhere((type) => type.code == code);

  /// Quest dan bonus weekly challenge tidak terkena daily cap.
  bool get countsTowardsDailyCap =>
      this != XpSourceType.quest && this != XpSourceType.weeklyChallenge;
}
