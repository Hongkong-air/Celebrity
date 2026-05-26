class Character {
  final String id;
  final String name;
  final String dynasty;
  final String description;
  final String avatarUrl;
  final List<String> specialties;
  final String? voiceId;

  Character({
    required this.id,
    required this.name,
    required this.dynasty,
    required this.description,
    required this.avatarUrl,
    required this.specialties,
    this.voiceId,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'],
      name: json['name'],
      dynasty: json['dynasty'],
      description: json['description'],
      avatarUrl: json['avatar_url'] ?? '',
      specialties: List<String>.from(json['specialties'] ?? []),
      voiceId: json['voice_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dynasty': dynasty,
      'description': description,
      'avatar_url': avatarUrl,
      'specialties': specialties,
      'voice_id': voiceId,
    };
  }
}