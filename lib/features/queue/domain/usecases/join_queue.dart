import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class JoinQueue extends UseCase<void,JoinQueueParams> {
  final QueueRepository repository;
   JoinQueue( this.repository);
   @override
 Future<Either<Failure, void>> call(JoinQueueParams params){
  return repository.joinQueue(uid: params.uid, code: params.code , name: params.displayname);
 }


}
class JoinQueueParams extends Equatable{

  const JoinQueueParams({required this.code,required this.uid , this.displayname});
  final String uid;
    final  String? displayname;
    final String code;
    
  @override
  List<Object?> get props => [uid, displayname,code];
}