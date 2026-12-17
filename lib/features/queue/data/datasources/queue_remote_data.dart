import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter_clean_starter/core/error/exceptions.dart';
import 'package:flutter_clean_starter/features/queue/data/models/queue_entry_model.dart';
import 'package:flutter_clean_starter/features/queue/data/models/queue_room_model.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';


abstract class QueueRemoteData {
  Future<String> createqueue({required String hostid, required String title});
  Future<bool> queueExists({required String code});
  Future<void> joinQueue({
    required String uid,
    required String code,
    String? name,
  });
  Future<void> leaveQueue({required String code, required String uid});
  Future<void> callnext({required String hostid, required String code});
  Future<void> setQueueopen({
    required String code,
    required bool opened,
    required String hostid,
  });
  Stream<QueueRoomEntity> watchQueueRoom({required String code});
  Stream<List<QueueEntryEntity>> watchQueueEntry({required String code});
}

class QueueFields {
  static const collection = 'rooms';
  static const hostId = 'hostId';
  static const title = 'title';
  static const isOpen = 'isOpen';
  static const lastTicketNumber = 'lastTicketNumber';
  static const createdAt = 'createdAt';
  static const uid = 'uid';
  static const displayname = 'displayname';

  static const joinedtime = 'joinedtime';

  static const ticketnum = 'ticketnum';
  static const status = 'status';
}

class QueueRemoteDataImpl implements QueueRemoteData {
  final FirebaseFirestore firestore;
  final Random _random;
  QueueRemoteDataImpl({required this.firestore, Random? random})
    : _random = random ?? Random.secure();
  static const _codeCharset = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const _rooms = 'rooms';
  static const _entries = 'entries';

  String normalizeCode(String code) => code.trim().toUpperCase();
  String generateCode() {
    return List.generate(
      6,
      (_) => _codeCharset[_random.nextInt(_codeCharset.length)],
    ).join();
  }

  DocumentReference<Map<String, dynamic>> _roomRef(String code) =>
      firestore.collection(_rooms).doc(normalizeCode(code));
  DocumentReference<Map<String, dynamic>> _entryRef(String code, String uid) =>
      _roomRef(code).collection(_entries).doc(uid);

  @override
  Future<bool> queueExists({required String code}) async {
    final snap = await _roomRef(code).get();
    return snap.exists;
  }

  @override
  Future<String> createqueue({
    required String hostid,
    required String title,
  }) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final id = generateCode();
      final ref = _roomRef(id);
      final created = await firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (snap.exists) return false;
        tx.set(ref, {
          QueueFields.hostId: hostid,
          QueueFields.title: title,
          QueueFields.isOpen: true,
          QueueFields.lastTicketNumber: 0,
          QueueFields.createdAt: FieldValue.serverTimestamp(),
        });
        return true;
      });
      if (created) return id;
    }
    throw const ServerException(
      message: 'Not able to create a queue, try again! ',
    );
  }

  @override
  Future<void> joinQueue({
    required String uid,
    required String code,
    String? name,
  }) async {
    final entryref = _entryRef(code, uid);
    final roomref = _roomRef(code);
    await firestore.runTransaction((tx) async {
      final roomsnap = await tx.get(roomref);
      final entrysnap = await tx.get(entryref);

      if (!roomsnap.exists) {
        throw const ServerException(message: 'Queue not found');
      }
      if (roomsnap.data()?[QueueFields.isOpen] != true) {
        throw const ServerException(message: 'Queue is closed!');
      }
      if (entrysnap.exists) {
        throw const ServerException(message: 'you are already joined!');
      }
      final current =
          (roomsnap.data()?[QueueFields.lastTicketNumber] as int?) ?? 0;
      final next = current + 1;
      tx.update(roomref, {QueueFields.lastTicketNumber: next});

      tx.set(entryref, {
        QueueFields.uid: uid,
        QueueFields.displayname: name,
        QueueFields.joinedtime: FieldValue.serverTimestamp(),
        QueueFields.status: EntryStatus.waiting.name,
        QueueFields.ticketnum: next,
      });
    });
  }

  @override
  Future<void> leaveQueue({required String code, required String uid}) async {
    final entryref = _entryRef(code, uid);
    await firestore.runTransaction((tx) async {
      final snap = await tx.get(entryref);
      if (!snap.exists) {
        throw const ServerException(message: 'you are not in this queue!');
      }
      if (snap.data()?[QueueFields.status] != EntryStatus.waiting.name) {
        throw const ServerException(message: 'you were alraedy called!');
      }
      tx.delete(entryref);
    });
  }

  @override
  Future<void> setQueueopen({
    required String code,
    required bool opened,
    required String hostid,
  }) async {
    final roomref = _roomRef(code);
    await firestore.runTransaction((tx) async {
      final snap = await tx.get(roomref);
      if (!snap.exists) {
        throw const ServerException(message: 'Queue does not exist!');
      }
      if (snap.data()?[QueueFields.hostId] != hostid) {
        throw const ServerException(message: 'only host can do that!');
      }
      tx.update(roomref, {QueueFields.isOpen: opened});
    });
  }

  @override
  Future<void> callnext({required String hostid, required String code}) async {
    final roomref = _roomRef(code);
    final query = await roomref
        .collection(_entries)
        .where(QueueFields.status, isEqualTo: EntryStatus.waiting.name)
        .orderBy(QueueFields.ticketnum)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw const ServerException(message: 'Nobody is waiting');
    }
    final entryref = query.docs.first.reference;
    await firestore.runTransaction((tx) async {
      final roomsnap = await tx.get(roomref);
      final entrysnap = await tx.get(entryref);

      if (!roomsnap.exists) {
        throw const ServerException(message: 'Queue not found!');
      }

      if (roomsnap.data()?[QueueFields.hostId] != hostid) {
        throw const ServerException(message: 'only host can do that!');
      }
      if (!entrysnap.exists ||
          entrysnap.data()?[QueueFields.status] != EntryStatus.waiting.name) {
        throw const ServerException(message: 'Entry not found!');
      }

      tx.update(entryref, {QueueFields.status: EntryStatus.called.name});
    });
  }

  @override
  Stream<QueueRoomEntity> watchQueueRoom({required String code}) {
    return _roomRef(code).snapshots().map((snap) {
      if (!snap.exists) {
        throw const ServerException(message: 'Queue not found!');
      }
   return QueueRoomModel.fromFirestore(code: code, data: snap.data()??{});
    });
  }

  @override
  Stream<List<QueueEntryEntity>> watchQueueEntry({required String code}) {
    return _roomRef(code)
        .collection(_entries)
        .orderBy(QueueFields.ticketnum)
        .snapshots()
        .map((query) => query.docs.map((doc) => QueueEntryModel.fromFirestore(uid: doc.id , data:doc.data() ))
        .toList());
  }
}
