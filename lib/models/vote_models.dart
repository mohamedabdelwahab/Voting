import 'package:hive/hive.dart';

part 'vote_models.g.dart';

@HiveType(typeId: 2)
class Vote extends HiveObject {
  @HiveField(0)
  final int id; // Unique identifier for the vote

  @HiveField(1)
  final String candidateId; // Single chosen candidate ID

  @HiveField(2)
  final bool isInvalid; // true if invalid ballot

  Vote({required this.id, required this.candidateId, this.isInvalid = false});
}
