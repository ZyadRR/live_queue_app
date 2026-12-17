import 'package:equatable/equatable.dart';

class QueueRoomEntity extends Equatable {
  final String code;
  final String hostid;
  final String title;
  final DateTime createdat;
  final bool opened;
  final int lastticket;
  const QueueRoomEntity({
    required this.code,
    required this.hostid,
    required this.title,
    required this.createdat,
    required this.lastticket,
    required this.opened,
  });
   @override
  List<Object?> get props => [code, hostid, title,createdat,lastticket,opened];
}
