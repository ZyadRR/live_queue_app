import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/call_next.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/join_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/leave_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/set_queue_open.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/watch_queue_entry.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/watch_queue_room.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_event.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_state.dart';

class QueueBloc extends Bloc<QueueEvent, QueueState> {
  QueueBloc({
    required this.watchQueueRoom,
    required this.watchQueueEntry,
    required this.joinQueue,
    required this.leaveQueue,
    required this.callNext,
    required this.setQueueOpen,
  }) : super(const QueueState()) {
   
    on<QueueRoomStarted>(_onStarted, transformer: restartable());
   
    on<QueueRequestJoin>(_onJoin, transformer: droppable());
    on<QueueLeaveRequest>(_onLeave, transformer: droppable());
    on<QueueCallNext>(_onCallNext, transformer: droppable());
    on<QueueSetOpen>(_onSetOpen, transformer: droppable());
  }

  final WatchQueueRoom watchQueueRoom;
  final WatchQueueEntry watchQueueEntry;
  final JoinQueue joinQueue;
  final LeaveQueue leaveQueue;
  final CallNext callNext;
  final SetQueueOpen setQueueOpen;

  int _feedbackSeq = 0;

  QueueFeedback _nextFeedback(String message) {
    _feedbackSeq += 1;
    return QueueFeedback(id: _feedbackSeq, msg: message);
  }

  Future<void> _onStarted(
    QueueRoomStarted event,
    Emitter<QueueState> emit,
  ) async {
    final code = event.code.trim().toUpperCase();

    emit(
      state.copyWith(
        status: QueueViewStatus.loading,
        code: code,
        uid: event.currentuid,
        clearError: true,
      ),
    );

    await Future.wait([
      emit.forEach<Either<Failure, QueueRoomEntity>>(
        watchQueueRoom(WatchQueueRoomParams(code: code)),
        onData: (result) => result.fold(
          (failure) => state.copyWith(
            status: QueueViewStatus.error,
            errormsg: failure.message,
          ),
          (room) => state.copyWith(
            status: QueueViewStatus.loaded,
            room: room,
            clearError: true,
          ),
        ),
        onError: (error, _) => state.copyWith(
          status: QueueViewStatus.error,
          errormsg: 'Lost connection to the queue. Please try again.',
        ),
      ),
      emit.forEach<Either<Failure, List<QueueEntryEntity>>>(
        watchQueueEntry(WatchQueueEntryParams(code: code)),
        onData: (result) => result.fold(
          (failure) => state.copyWith(feedback: _nextFeedback(failure.message)),
          (entries) => state.copyWith(entries: entries),
        ),
        onError: (error, _) => state.copyWith(
          feedback: _nextFeedback('Live list error. Please try again.'),
        ),
      ),
    ]);
  }

  Future<void> _onJoin(
    QueueRequestJoin event,
    Emitter<QueueState> emit,
  ) async {
    if (state.code.isEmpty || state.uid.isEmpty) return;

    final result = await joinQueue(
      JoinQueueParams(
        code: state.code,
        uid: state.uid,
        displayname: event.name,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(feedback: _nextFeedback(failure.message))),
      (_) {}, // success: the live stream delivers the new entry
    );
  }

  Future<void> _onLeave(
    QueueLeaveRequest event,
    Emitter<QueueState> emit,
  ) async {
    if (state.code.isEmpty || state.uid.isEmpty) return;

    final result = await leaveQueue(
      LeaveQueueParams(code: state.code, uid: state.uid),
    );

    result.fold(
      (failure) => emit(state.copyWith(feedback: _nextFeedback(failure.message))),
      (_) {},
    );
  }

  Future<void> _onCallNext(
    QueueCallNext event,
    Emitter<QueueState> emit,
  ) async {
    if (!state.ishost) return; 

    final result = await callNext(
      CallNextParams(code: state.code, hostid: state.uid),
    );

    result.fold(
      (failure) => emit(state.copyWith(feedback: _nextFeedback(failure.message))),
      (_) {},
    );
  }

  Future<void> _onSetOpen(
    QueueSetOpen event,
    Emitter<QueueState> emit,
  ) async {
    if (!state.ishost) return;

    final result = await setQueueOpen(
      SetQueueOpenParams(
        code: state.code,
        opened: event.isopen,
        hostid: state.uid,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(feedback: _nextFeedback(failure.message))),
      (_) {},
    );
  }
}