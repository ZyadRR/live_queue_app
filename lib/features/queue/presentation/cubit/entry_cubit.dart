import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/create_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/queue_exsists.dart';
// + imports for CreateQueue, CreateQueueParams, QueueExsists, QueueExsistsParams

enum EntryStatus2 { idle, loading, ready, error }

class EntryState extends Equatable {
  const EntryState({this.status = EntryStatus2.idle, this.code = '', this.message});

  final EntryStatus2 status;
  final String code;
  final String? message;

  @override
  List<Object?> get props => [status, code, message];
}

class EntryCubit extends Cubit<EntryState> {
  EntryCubit({required this.createQueue, required this.queueExists})
      : super(const EntryState());

  final CreateQueue createQueue;
  final QueueExsists queueExists;

  Future<void> create({required String hostUid, required String title}) async {
    if (title.trim().isEmpty) {
      emit(const EntryState(status: EntryStatus2.error, message: 'Enter a title'));
      return;
    }
    emit(const EntryState(status: EntryStatus2.loading));

    final result = await createQueue(
      CreateQueueParams(hostid: hostUid, title: title.trim()),
    );
    result.fold(
      (f) => emit(EntryState(status: EntryStatus2.error, message: f.message)),
      (code) => emit(EntryState(status: EntryStatus2.ready, code: code)),
    );
  }

  Future<void> join(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      emit(const EntryState(status: EntryStatus2.error, message: 'Enter a code'));
      return;
    }
    emit(const EntryState(status: EntryStatus2.loading));

    final result = await queueExists(QueueExsistsParams(code: code));
    result.fold(
      (f) => emit(EntryState(status: EntryStatus2.error, message: f.message)),
      (exists) => emit(
        exists
            ? EntryState(status: EntryStatus2.ready, code: code)
            : const EntryState(status: EntryStatus2.error, message: 'Queue not found'),
      ),
    );
  }

  void reset() => emit(const EntryState());
}