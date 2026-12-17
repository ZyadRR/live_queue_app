import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class CallNext extends UseCase<void,CallNextParams> {
  final QueueRepository repository;
   CallNext( this.repository);
   @override
 Future<Either<Failure, void>> call(CallNextParams params){
  return repository.callnext(hostid: params.hostid, code: params.code);


}
}
class CallNextParams extends Equatable{

  const CallNextParams({required this.code,required this.hostid});
  final String hostid;

    final String code;
    
  @override
  List<Object?> get props => [hostid,code];
}