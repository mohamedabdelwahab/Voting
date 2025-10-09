import 'package:hive/hive.dart';
import 'package:voting/models/candidate.dart';

@HiveType(typeId: 4)
class CandidateCollection extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<Candidate> candidates;

  CandidateCollection({
    required this.id,
    required this.name,
    required this.candidates,
  });

  factory CandidateCollection.fromJson(Map<String, dynamic> json) =>
      CandidateCollection(
        id: json['id'] as String,
        name: json['name'] as String,
        candidates: (json['candidates'] as List<dynamic>)
            .map((e) => Candidate.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'candidates': candidates.map((c) => c.toJson()).toList(),
      };
}

class CandidateCollectionAdapter extends TypeAdapter<CandidateCollection> {
  @override
  final int typeId = 4;

  @override
  CandidateCollection read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return CandidateCollection(
      id: fields[0] as String,
      name: fields[1] as String,
      candidates: (fields[2] as List).cast<Candidate>(),
    );
  }

  @override
  void write(BinaryWriter writer, CandidateCollection obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.candidates);
  }
}
