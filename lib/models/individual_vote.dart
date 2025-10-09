import 'package:hive/hive.dart';

/// Individual voting record.
///
/// Use this model for districts where voters pick candidate(s) directly.
/// - Single-seat ballots: store a single candidate id in [candidateIds].
/// - Multi-seat ballots: store multiple candidate ids in [candidateIds].
/// - Invalid ballots: set [isInvalid] = true and leave [candidateIds] empty.
@HiveType(typeId: 6)
class IndividualVote extends HiveObject {
  /// Monotonically increasing identifier per district box.
  @HiveField(0)
  final int id;

  /// One or more candidate ids chosen in the same ballot.
  @HiveField(1)
  final List<String> candidateIds;

  /// Whether the ballot is invalid/spoiled.
  @HiveField(2)
  final bool isInvalid;

   IndividualVote({
    required this.id,
    required this.candidateIds,
    this.isInvalid = false,
  });
}

class IndividualVoteAdapter extends TypeAdapter<IndividualVote> {
  @override
  final int typeId = 6;

  @override
  IndividualVote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return IndividualVote(
      id: fields[0] as int,
      candidateIds: (fields[1] as List).cast<String>(),
      isInvalid: (fields[2] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, IndividualVote obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.candidateIds)
      ..writeByte(2)
      ..write(obj.isInvalid);
  }
}
