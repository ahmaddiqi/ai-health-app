// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'llm_config.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LlmConfigAdapter extends TypeAdapter<LlmConfig> {
  @override
  final int typeId = 0;

  @override
  LlmConfig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LlmConfig(
      apiKey: fields[0] as String,
      baseUrl: fields[1] as String,
      model: fields[2] as String,
      provider: fields[3] as LlmProvider,
    );
  }

  @override
  void write(BinaryWriter writer, LlmConfig obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.apiKey)
      ..writeByte(1)
      ..write(obj.baseUrl)
      ..writeByte(2)
      ..write(obj.model)
      ..writeByte(3)
      ..write(obj.provider);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LlmConfigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
