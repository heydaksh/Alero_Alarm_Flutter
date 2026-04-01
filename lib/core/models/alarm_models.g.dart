// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AlarmModelAdapter extends TypeAdapter<AlarmModel> {
  @override
  final int typeId = 0;

  @override
  AlarmModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AlarmModel(
      id: fields[0] as String,
      time: fields[1] as DateTime,
      isEnabled: fields[2] as bool,
      label: fields[3] as String,
      isSmartWakeEnabled: fields[4] as bool,
      wakeWindowMinutes: fields[5] as int,
      requiresShake: fields[6] as bool,
      shakeTarget: fields[7] as int,
      requiresQrScan: fields[8] as bool,
      qrTargetData: fields[9] as String?,
      repeatDays: (fields[10] as List).cast<int>(),
      snoozeDurationMinutes: fields[11] == null ? 5 : fields[11] as int,
    );
  }

  @override
  void write(BinaryWriter writer, AlarmModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.time)
      ..writeByte(2)
      ..write(obj.isEnabled)
      ..writeByte(3)
      ..write(obj.label)
      ..writeByte(4)
      ..write(obj.isSmartWakeEnabled)
      ..writeByte(5)
      ..write(obj.wakeWindowMinutes)
      ..writeByte(6)
      ..write(obj.requiresShake)
      ..writeByte(7)
      ..write(obj.shakeTarget)
      ..writeByte(8)
      ..write(obj.requiresQrScan)
      ..writeByte(9)
      ..write(obj.qrTargetData)
      ..writeByte(10)
      ..write(obj.repeatDays)
      ..writeByte(11)
      ..write(obj.snoozeDurationMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlarmModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
