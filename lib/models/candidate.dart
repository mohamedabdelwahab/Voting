class Candidate {
  final String id;
  final String name;
  final String nickName;

  final String? avatarUrl;
  int votes;

  Candidate({
    required this.id,
    required this.name,
    required this.nickName,

    this.avatarUrl,
    this.votes = 0,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) => Candidate(
    id: json['id'] as String,
    name: json['name'] as String,
    nickName: json['nickName'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    votes: json['votes'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nickName': nickName,
    'avatarUrl': avatarUrl,
    'votes': votes,
  };
}
