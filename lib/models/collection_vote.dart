import 'package:hive/hive.dart';

/// Collection voting record.
///
/// Use this model for districts where voters select a single collection
/// (e.g., a party list or predefined slate) instead of individual candidates.
/// - A valid ballot stores the chosen [collectionId].
/// - An invalid ballot sets [isInvalid] = true and leaves [collectionId] empty.
@HiveType(typeId: 7)
class CollectionVote extends HiveObject {
  /// Monotonically increasing identifier per district box.
  @HiveField(0)
  final int id;

  /// The selected collection id. Empty when [isInvalid] is true.
  @HiveField(1)
  final String collectionId;

  /// Whether the ballot is invalid/spoiled.
  @HiveField(2)
  final bool isInvalid;

  CollectionVote({
    required this.id,
    required this.collectionId,
    this.isInvalid = false,
  });
}

class CollectionVoteAdapter extends TypeAdapter<CollectionVote> {
  @override
  final int typeId = 7;

  @override
  CollectionVote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return CollectionVote(
      id: fields[0] as int,
      collectionId: (fields[1] as String?) ?? '',
      isInvalid: (fields[2] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, CollectionVote obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.collectionId)
      ..writeByte(2)
      ..write(obj.isInvalid);
  }
}
