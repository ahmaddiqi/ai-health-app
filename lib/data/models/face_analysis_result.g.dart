// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_analysis_result.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FaceAnalysisResultAdapter extends TypeAdapter<FaceAnalysisResult> {
  @override
  final int typeId = 2;

  @override
  FaceAnalysisResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FaceAnalysisResult(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      risikoIndex: fields[2] as int,
      alasanSingkat: fields[3] as String,
      saran: (fields[4] as List).cast<String>(),
      indikator: (fields[5] as Map).cast<String, String>(),
      cacheKey: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FaceAnalysisResult obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.risikoIndex)
      ..writeByte(3)
      ..write(obj.alasanSingkat)
      ..writeByte(4)
      ..write(obj.saran)
      ..writeByte(5)
      ..write(obj.indikator)
      ..writeByte(6)
      ..write(obj.cacheKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FaceAnalysisResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
