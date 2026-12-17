import 'package:equatable/equatable.dart';

class QueueEntryEntity extends Equatable {
  final String uid;
  final int ticketnum;
  final String? displayname;
  final DateTime joinedtime;
  final EntryStatus status;
  const QueueEntryEntity({
    required this.uid,
    required this.status,
    required this.joinedtime,
    required this.ticketnum,
    this.displayname,
  });
  @override
  List<Object?> get props => [uid, status, joinedtime,ticketnum,displayname];
}

enum EntryStatus { waiting, called }


int? positionof(List<QueueEntryEntity>entries , String uid){
QueueEntryEntity? current;
for (final entry in entries){
  if(entry.uid==uid){
    current=entry;
  }
}
if(current==null){
  return null;
}
if(current.status!=EntryStatus.waiting){
  return null;
}
int ahead = 0;
for(final entry in entries){
  if(entry.status==EntryStatus.waiting && entry.ticketnum<current.ticketnum){
    ahead++;
  }
}
return ahead+1;
}