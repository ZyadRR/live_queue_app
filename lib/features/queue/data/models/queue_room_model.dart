import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_clean_starter/features/queue/data/datasources/queue_remote_data.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';

class QueueRoomModel extends QueueRoomEntity {
  const QueueRoomModel({
    required super.code,
    required super.createdat,
    required super.hostid,
    required super.title,
    required super.lastticket,
    required super.opened,
  });
 factory QueueRoomModel.fromFirestore({
  required String code,
  required Map<String, dynamic> data,
}) {
  return QueueRoomModel(
    code: code,
    createdat:
        (data[QueueFields.createdAt] as Timestamp?)?.toDate() ?? DateTime.now(),
    hostid: (data[QueueFields.hostId] as String?) ?? '',
    title: (data[QueueFields.title] as String?) ?? '',
    lastticket: (data[QueueFields.lastTicketNumber] as int?) ?? 0,
    opened: (data[QueueFields.isOpen] as bool?) ?? false,
  );
}
}
