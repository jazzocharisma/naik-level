/// Tingkat kesulitan aktivitas (PRD F4-AC1). `code` adalah nilai di database.
enum Difficulty {
  easy('easy'),
  normal('normal'),
  hard('hard');

  const Difficulty(this.code);

  final String code;

  static Difficulty fromCode(String code) =>
      Difficulty.values.firstWhere((difficulty) => difficulty.code == code);
}
