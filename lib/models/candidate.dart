import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Candidate extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String nickName;

  @HiveField(3)
  final String? avatarUrl;

  @HiveField(4)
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

class CandidateAdapter extends TypeAdapter<Candidate> {
  @override
  final int typeId = 1;

  @override
  Candidate read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Candidate(
      id: fields[0] as String,
      name: fields[1] as String,
      nickName: fields[2] as String,
      avatarUrl: fields[3] as String?,
      votes: (fields[4] as int?) ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, Candidate obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nickName)
      ..writeByte(3)
      ..write(obj.avatarUrl)
      ..writeByte(4)
      ..write(obj.votes);
  }
}
