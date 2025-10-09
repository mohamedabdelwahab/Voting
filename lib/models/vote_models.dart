import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class Vote extends HiveObject {
  @HiveField(0)
  final int id; // Unique identifier for the vote

  // For legacy single-candidate votes
  @HiveField(1)
  final String? candidateId;

  @HiveField(2)
  final bool isInvalid; // true if invalid ballot

  // For collection-based voting
  @HiveField(3)
  final String? collectionId;

  // For multi-seat voting (store selected candidate IDs)
  @HiveField(4)
  final List<String>? selectedCandidateIds;

  Vote({
    required this.id,
    this.candidateId,
    this.isInvalid = false,
    this.collectionId,
    this.selectedCandidateIds,
  });
}

class VoteAdapter extends TypeAdapter<Vote> {
  @override
  final int typeId = 2;

  @override
  Vote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }

    // Backward compatibility: older records may only have fields 0..2
    return Vote(
      id: fields[0] as int,
      candidateId: fields.containsKey(1) ? fields[1] as String? : null,
      isInvalid: fields.containsKey(2) ? fields[2] as bool : false,
      collectionId: fields.containsKey(3) ? fields[3] as String? : null,
      selectedCandidateIds:
          fields.containsKey(4) ? (fields[4] as List?)?.cast<String>() : null,
    );
  }

  @override
  void write(BinaryWriter writer, Vote obj) {
    // Write only non-null optional fields but keep deterministic field order
    final entries = <int, dynamic>{
      0: obj.id,
      1: obj.candidateId,
      2: obj.isInvalid,
      3: obj.collectionId,
      4: obj.selectedCandidateIds,
    };

    // Count non-null values while ensuring legacy readers can still parse
    final nonNullEntries = entries.entries.where((e) =>
        e.key == 0 || e.key == 2 || e.value != null); // id and isInvalid always

    writer
      ..writeByte(nonNullEntries.length)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(2)
      ..write(obj.isInvalid);

    if (obj.candidateId != null) {
      writer
        ..writeByte(1)
        ..write(obj.candidateId);
    }
    if (obj.collectionId != null) {
      writer
        ..writeByte(3)
        ..write(obj.collectionId);
    }
    if (obj.selectedCandidateIds != null) {
      writer
        ..writeByte(4)
        ..write(obj.selectedCandidateIds);
    }
  }
}
