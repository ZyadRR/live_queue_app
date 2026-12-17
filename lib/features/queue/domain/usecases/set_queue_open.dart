import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class SetQueueOpen extends UseCase<void,SetQueueOpenParams> {
  final QueueRepository repository;
   SetQueueOpen( this.repository);
   @override
 Future<Either<Failure, void>> call(SetQueueOpenParams params){
  return repository.setQueueopen(code: params.code, opened: params.opened, hostid: params.hostid);
 }


}
class SetQueueOpenParams extends Equatable{

  const SetQueueOpenParams({required this.code,required this.opened ,required this.hostid});
  final bool opened;
    final String code;
    final String hostid;
  @override
  List<Object?> get props => [opened,code];
}