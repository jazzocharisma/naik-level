/// Asal sebuah baris di ledger `xp_events` (PRD 7.8).
///
/// `code` adalah nilai yang disimpan di database.
enum XpSourceType {
  activity('activity'),
  quest('quest'),
  achievement('achievement'),
  finance('finance'),
  financeSavings('finance_savings'),
  streak('streak');

  const XpSourceType(this.code);

  final String code;

  static XpSourceType fromCode(String code) =>
      XpSourceType.values.firstWhere((type) => type.code == code);

  /// XP quest tidak terkena daily cap (PRD 7.5).
  bool get countsTowardsDailyCap => this != XpSourceType.quest;
}
