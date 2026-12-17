import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class CreateQueue extends UseCase<String,CreateQueueParams> {
  final QueueRepository repository;
   CreateQueue( this.repository);
   @override
 Future<Either<Failure, String>> call(CreateQueueParams params){
  return repository.createQueue(hostid: params.hostid, title: params.title);
 }


}
class CreateQueueParams extends Equatable{

  const CreateQueueParams({required this.hostid,required this.title});
  final String hostid;
    final  String title;
    
  @override
  List<Object?> get props => [hostid, title];
}