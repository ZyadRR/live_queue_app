import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';

import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class WatchQueueEntry extends StreamUseCase<List<QueueEntryEntity>,WatchQueueEntryParams> {
  final QueueRepository repository;
   WatchQueueEntry( this.repository);
Stream<Either<Failure, List<QueueEntryEntity>>> call(WatchQueueEntryParams params){
  return repository.watchQueueEntry(code: params.code);
 
 }


}
class WatchQueueEntryParams extends Equatable{

  const WatchQueueEntryParams({required this.code});
  
    final String code;
    
  @override
  List<Object?> get props => [code];
}