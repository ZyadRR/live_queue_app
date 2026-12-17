import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/exceptions.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/queue/data/datasources/queue_remote_data.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';


class QueueRepositoryImpl implements QueueRepository {
  final QueueRemoteData remoteDatasrc;
  QueueRepositoryImpl({required this.remoteDatasrc});
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on FirebaseException catch (e) {
      return Left(_mapFirebase(e));
    }
  }

  Failure _mapFirebase(FirebaseException e) {
    if (e.code == 'unavailable') return const NetworkFailure();
    return ServerFailure(e.message ?? 'Something went wrong (${e.code})');
  }

  @override
  Future<Either<Failure, String>> createQueue({
    required String hostid,
    required String title,
  }) => _guard(() => remoteDatasrc.createqueue(hostid: hostid, title: title));

  @override
  Future<Either<Failure, void>> joinQueue({
    required String uid,
    required String code,
    String? name,
  }) => _guard(() => remoteDatasrc.joinQueue(uid: uid, code: code,name: name));
  @override
  Future<Either<Failure, void>> setQueueopen({
    required String code,
    required bool opened,
    required String hostid
  }) => _guard(
    () =>
        remoteDatasrc.setQueueopen(code: code, opened: opened, hostid: hostid),
  );
  @override
  Future<Either<Failure, void>> callnext({
    required String hostid,
    required String code,
  }) => _guard(() => remoteDatasrc.callnext(hostid: hostid, code: code));
  @override
  Future<Either<Failure, void>> leaveQueue({
    required String code,
    required String uid,
  }) => _guard(() => remoteDatasrc.leaveQueue(code: code, uid: uid));
  @override
  Future<Either<Failure, bool>> queueExists({required String code}) =>
      _guard(() => remoteDatasrc.queueExists(code: code));
@override

Stream<Either<Failure, List<QueueEntryEntity>>> watchQueueEntry({
  required String code,
}) async* {
  try {
    await for (final entries in remoteDatasrc.watchQueueEntry(code: code)) {
      yield Right(entries);
    }
  } on ServerException catch (e) {
    yield Left(ServerFailure(e.message, statusCode: e.statusCode));
  } on FirebaseException catch (e) {
    yield Left(_mapFirebase(e));
  }
}
@override

Stream<Either<Failure,QueueRoomEntity>> watchQueueRoom({
  required String code,
}) async* {
  try {
    await for (final rooms in remoteDatasrc.watchQueueRoom(code: code)) {
      yield Right(rooms);
    }
  } on ServerException catch (e) {
    yield Left(ServerFailure(e.message, statusCode: e.statusCode));
  } on FirebaseException catch (e) {
    yield Left(_mapFirebase(e));
  }
}

}

