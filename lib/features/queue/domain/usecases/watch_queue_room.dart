import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_room_entity.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class WatchQueueRoom extends StreamUseCase<QueueRoomEntity,WatchQueueRoomParams> {
  final QueueRepository repository;
   WatchQueueRoom( this.repository);
Stream<Either<Failure, QueueRoomEntity>> call(WatchQueueRoomParams params){
  return repository.watchQueueRoom(code: params.code);
 
 }


}
class WatchQueueRoomParams extends Equatable{

  const WatchQueueRoomParams({required this.code});
  
    final String code;
    
  @override
  List<Object?> get props => [code];
}