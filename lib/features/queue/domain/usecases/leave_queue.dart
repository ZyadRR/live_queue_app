import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class LeaveQueue extends UseCase<void,LeaveQueueParams> {
  final QueueRepository repository;
   LeaveQueue( this.repository);
   @override
 Future<Either<Failure, void>> call(LeaveQueueParams params){
  return repository.leaveQueue(code: params.code, uid: params.uid);
 }


}
class LeaveQueueParams extends Equatable{

  const LeaveQueueParams({required this.code,required this.uid});
  final String uid;
    final  String code;
    
  @override
  List<Object?> get props => [uid, code];
}