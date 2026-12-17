
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';

enum QueueViewStatus { loading, loaded, error }

class QueueFeedback extends Equatable{
final String msg;
final int id;
const QueueFeedback({required this.id,required this.msg});
  @override
  List<Object?> get props => [id, msg];
}

class QueueState extends Equatable {
  final String code;
  final String uid;
  final List<QueueEntryEntity> entries;
  final String? errormsg;
  final QueueViewStatus status;
  final QueueRoomEntity? room;
  final QueueFeedback? feedback;
 const QueueState({
    this.code = '',
    this.entries = const [],
    this.errormsg ,
    this.status = QueueViewStatus.loading,
    this.uid = '',
    this.room,
    this.feedback
  });
QueueState copyWith({
    QueueViewStatus? status,
    String? code,
    String? uid,
    QueueRoomEntity? room,
    List<QueueEntryEntity>? entries,
    String? errormsg,
    QueueFeedback? feedback,
    bool clearError = false,
  }) {
    return QueueState(
      status: status ?? this.status,
      code: code ?? this.code,
      uid: uid ?? this.uid,
      room: room ?? this.room,
    entries: entries ?? this.entries,
      errormsg: clearError ? null : (errormsg ?? this.errormsg),
      feedback: feedback ?? this.feedback,
    );
  }
 get ishost => room?.hostid==uid;
QueueEntryEntity? get getentry{
  for(final entry in entries){
    if(entry.uid==uid){
      return entry;
    }
  }
 return null;
}
 int? get position => positionof(entries, uid);
  @override
  List<Object?> get props =>
      [status, code, uid, room, entries, errormsg, feedback];
}

