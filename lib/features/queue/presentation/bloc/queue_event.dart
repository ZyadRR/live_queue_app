import 'package:equatable/equatable.dart';

abstract class QueueEvent extends Equatable {
const QueueEvent();

@override
  List<Object?> get props => [];
}
class QueueRoomStarted extends QueueEvent{
  final String code;
  final String currentuid;
  const QueueRoomStarted({required this.code,required this.currentuid});
  @override
  List<Object?> get props => [code,currentuid];
}

class QueueRequestJoin extends QueueEvent{
  final String? name;
  const QueueRequestJoin({this.name});
  @override
  List<Object?> get props => [name];
}
class QueueLeaveRequest extends QueueEvent{
  const QueueLeaveRequest();
  @override
  List<Object?> get props => [];
}
class QueueCallNext extends QueueEvent{
  const QueueCallNext();
    @override
  List<Object?> get props => [];
}
class QueueSetOpen extends QueueEvent{
  final bool isopen;
 const QueueSetOpen({required this.isopen});
    @override
  List<Object?> get props => [isopen];
}