/// Enam stat karakter (PRD F3). `code` adalah nilai yang disimpan di database.
enum StatKey {
  str('STR', 'Strength'),
  intelligence('INT', 'Intelligence'),
  vit('VIT', 'Vitality'),
  cha('CHA', 'Charisma'),
  dis('DIS', 'Discipline'),
  wlt('WLT', 'Wealth');

  const StatKey(this.code, this.label);

  final String code;
  final String label;

  static StatKey fromCode(String code) =>
      StatKey.values.firstWhere((s) => s.code == code);
}
