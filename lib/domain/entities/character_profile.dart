/// Karakter yang dimainkan pengguna (tabel `characters`, PRD F1).
///
/// `createdAt` disimpan sebagai instan UTC; lapisan presentasi mengonversinya
/// ke lokal bila perlu.
class CharacterProfile {
  const CharacterProfile({
    required this.id,
    required this.name,
    required this.avatarId,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int avatarId;
  final DateTime createdAt;

  CharacterProfile copyWith({String? name, int? avatarId}) {
    return CharacterProfile(
      id: id,
      name: name ?? this.name,
      avatarId: avatarId ?? this.avatarId,
      createdAt: createdAt,
    );
  }
}
