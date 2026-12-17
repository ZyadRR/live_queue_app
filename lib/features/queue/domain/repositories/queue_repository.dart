import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';

abstract class QueueRepository {
  Future<Either<Failure, String>> createQueue({
    required String hostid,
    required String title,
  });
  Future<Either<Failure, bool>> queueExists({
    required String code,
  });
  Future<Either<Failure, void>> joinQueue({
    required String uid,
    required String code,
    String? name
  });
  Future<Either<Failure, void>> leaveQueue({
    required String code,
    required String uid
  });
  Future<Either<Failure, void>> callnext({
    required String hostid,
    required String code,
  });
  Future<Either<Failure, void>> setQueueopen({
    required String code,
    required bool opened,
    required String hostid
  });
Stream<Either<Failure, QueueRoomEntity>> watchQueueRoom({required String code});
Stream<Either<Failure, List<QueueEntryEntity>>> watchQueueEntry({required String code});
}
