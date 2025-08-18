import 'candidate.dart';

class VoteState {
  final List<Candidate> candidates;
  int invalidVotes;

  VoteState({required this.candidates, this.invalidVotes = 0});

  int get validVotes => candidates.fold(0, (s, c) => s + c.votes);
  int get totalVotes => validVotes + invalidVotes;

  factory VoteState.fromJson(Map<String, dynamic> json) => VoteState(
    candidates:
        (json['candidates'] as List<dynamic>)
            .map((e) => Candidate.fromJson(e as Map<String, dynamic>))
            .toList(),
    invalidVotes: json['invalidVotes'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'candidates': candidates.map((e) => e.toJson()).toList(),
    'invalidVotes': invalidVotes,
  };
}
