import 'package:hive/hive.dart';
import 'package:voting/models/district.dart';

@HiveType(typeId: 5)
class Government extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<District> districts;

  Government({
    required this.id,
    required this.name,
    required this.districts,
  });

  factory Government.fromJson(Map<String, dynamic> json) => Government(
        id: json['id'] as String,
        name: json['name'] as String,
        districts: (json['districts'] as List<dynamic>)
            .map((e) => District.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'districts': districts.map((d) => d.toJson()).toList(),
      };
}

class GovernmentAdapter extends TypeAdapter<Government> {
  @override
  final int typeId = 5;

  @override
  Government read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Government(
      id: fields[0] as String,
      name: fields[1] as String,
      districts: (fields[2] as List).cast<District>(),
    );
  }

  @override
  void write(BinaryWriter writer, Government obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.districts);
  }
}
