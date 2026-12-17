import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';

class QueueExsists extends UseCase<bool,QueueExsistsParams> {
  final QueueRepository repository;
   QueueExsists( this.repository);
   @override
 Future<Either<Failure, bool>> call(QueueExsistsParams params){
  return repository.queueExists(code: params.code);
 }


}
class QueueExsistsParams extends Equatable{

  const QueueExsistsParams({required this.code});
  
    final String code;
    
  @override
  List<Object?> get props => [code];
}