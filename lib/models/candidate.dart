class Candidate {
  final String id;
  final String name;
  final String? avatarUrl;
  int votes;

  Candidate({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.votes = 0,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) => Candidate(
    id: json['id'] as String,
    name: json['name'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    votes: json['votes'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatarUrl': avatarUrl,
    'votes': votes,
  };
}
