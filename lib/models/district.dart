import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/vote_models.dart';
import 'package:voting/models/candidate_collection.dart';
import 'package:voting/data/app_data.dart';

@HiveType(typeId: 3)
class District extends HiveObject {
  @HiveField(0)
  String identifier;

  @HiveField(1)
  String name;

  @HiveField(2)
  int seats;

  @HiveField(3)
  Color color;

  @HiveField(4)
  String icon;

  @HiveField(5)
  List<Candidate> candidates;

  @HiveField(6)
  bool hasVotes;

  @HiveField(7)
  String governmentId; // may be empty for legacy

  @HiveField(8)
  List<CandidateCollection>? candidateCollections;

  District({
    required this.identifier,
    required this.name,
    required this.seats,
    required this.color,
    required this.icon,
    required this.candidates,
    required this.governmentId,
    this.candidateCollections,
    this.hasVotes = false,
  });

  factory District.fromJson(Map<String, dynamic> json) => District(
        identifier: json['identifier'] as String,
        name: json['name'] as String,
        seats: json['seats'] as int,
        color: Color(int.parse(json['color'] as String)),
        icon: json['icon'] as String,
        candidates: (json['candidates'] as List<dynamic>)
            .map((e) => Candidate.fromJson(e as Map<String, dynamic>))
            .toList(),
        governmentId: json['governmentId'] as String? ?? '',
        candidateCollections: (json['candidateCollections'] as List<dynamic>?)
            ?.map((e) => CandidateCollection.fromJson(e))
            .toList(),
        hasVotes: json['hasVotes'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'identifier': identifier,
        'name': name,
        'seats': seats,
        'color': color.value.toString(),
        'icon': icon,
        'candidates': candidates.map((c) => c.toJson()).toList(),
        'governmentId': governmentId,
        'candidateCollections':
            candidateCollections?.map((c) => c.toJson()).toList(),
        'hasVotes': hasVotes,
      };

  bool get isCollectionVoting =>
      candidateCollections != null && candidateCollections!.isNotEmpty;

  /// تحميل جميع الدوائر مع حالة التصويت (demo data)
  static Future<List<District>> loadAllDistricts() async {
    // Use bundled sample data as default source.
    final districts = List<District>.from(AppData.sampleDistricts);

    // تحميل حالة كل دائرة مع التوافق القديم
    for (final d in districts) {
      // legacy key
      final legacyKey = 'votes_${d.identifier}';
      final newKey = d.governmentId.isNotEmpty
          ? 'votes_${d.governmentId}_${d.identifier}'
          : legacyKey;
      final legacyBox = await Hive.openBox<Vote>(legacyKey);
      final newBox = await Hive.openBox<Vote>(newKey);
      d.hasVotes = (legacyBox.isNotEmpty) || (newBox.isNotEmpty);
    }

    return districts;
  }
}

class DistrictAdapter extends TypeAdapter<District> {
  @override
  final int typeId = 3;

  @override
  District read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return District(
      identifier: fields[0] as String,
      name: fields[1] as String,
      seats: fields[2] as int,
      color: Color((fields[3] as int)),
      icon: fields[4] as String,
      candidates: (fields[5] as List).cast<Candidate>(),
      hasVotes: (fields[6] as bool?) ?? false,
      governmentId: (fields[7] as String?) ?? '',
      candidateCollections:
          (fields[8] as List?)?.cast<CandidateCollection>(),
    );
  }

  @override
  void write(BinaryWriter writer, District obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.identifier)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.seats)
      ..writeByte(3)
      ..write(obj.color.value)
      ..writeByte(4)
      ..write(obj.icon)
      ..writeByte(5)
      ..write(obj.candidates)
      ..writeByte(6)
      ..write(obj.hasVotes)
      ..writeByte(7)
      ..write(obj.governmentId)
      ..writeByte(8)
      ..write(obj.candidateCollections);
  }
}
