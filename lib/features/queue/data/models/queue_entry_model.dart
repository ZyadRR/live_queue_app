import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class QueueEntryModel extends QueueEntryEntity {
  const QueueEntryModel({
    required super.uid,
    required super.ticketnum,
    required super.status,
    required super.joinedtime,
    super.displayname,
  });
  factory QueueEntryModel.fromFirestore({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    return QueueEntryModel(
      uid: uid,
      ticketnum: (data['ticketnum'] as int?)??0,
      status: data['status'] =='called'?EntryStatus.called:EntryStatus.waiting, 
      joinedtime: (data['joinedtime'] as Timestamp?)?.toDate()??DateTime.now(),
      displayname: (data['displayname'] as String?)
    );
  }
}
