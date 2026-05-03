// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_log_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FoodLogEntryAdapter extends TypeAdapter<FoodLogEntry> {
  @override
  final int typeId = 4;

  @override
  FoodLogEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FoodLogEntry(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      items: (fields[2] as List).cast<FoodItem>(),
      totalKaloriKkal: fields[3] as double,
      totalGulaGram: fields[4] as double,
      catatan: fields[5] as String,
      cacheKey: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FoodLogEntry obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.items)
      ..writeByte(3)
      ..write(obj.totalKaloriKkal)
      ..writeByte(4)
      ..write(obj.totalGulaGram)
      ..writeByte(5)
      ..write(obj.catatan)
      ..writeByte(6)
      ..write(obj.cacheKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoodLogEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
