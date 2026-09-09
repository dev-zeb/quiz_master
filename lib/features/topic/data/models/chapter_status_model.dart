import 'package:hive/hive.dart';
import 'package:quiz_master/features/topic/data/models/chapter_model.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

@HiveType(typeId: 5)
class ChapterStatusModel {
  @HiveField(0)
  final String topicId;

  @HiveField(1)
  final String chapterId;

  @HiveField(2)
  final String status;

  const ChapterStatusModel({
    required this.topicId,
    required this.chapterId,
    required this.status,
  });

  String get id => keyFor(topicId: topicId, chapterId: chapterId);

  ChapterStatus get statusEntity => ChapterStatusX.fromName(status);

  factory ChapterStatusModel.fromEntity({
    required String topicId,
    required String chapterId,
    required ChapterStatus status,
  }) {
    return ChapterStatusModel(
      topicId: topicId,
      chapterId: chapterId,
      status: status.storageName,
    );
  }

  static String keyFor({required String topicId, required String chapterId}) {
    return '$topicId::$chapterId';
  }
}

class ChapterStatusModelAdapter extends TypeAdapter<ChapterStatusModel> {
  @override
  final int typeId = 5;

  @override
  ChapterStatusModel read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final fieldCount = reader.readByte();

    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return ChapterStatusModel(
      topicId: fields[0] as String,
      chapterId: fields[1] as String,
      status: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ChapterStatusModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.topicId)
      ..writeByte(1)
      ..write(obj.chapterId)
      ..writeByte(2)
      ..write(obj.status);
  }
}
