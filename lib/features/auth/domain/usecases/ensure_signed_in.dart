import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_clean_starter/features/auth/domain/repositories/auth_repository.dart';

class ensureSignedIn extends UseCase<AuthUser,NoParams>{

 final AuthRepository _repository;
   ensureSignedIn( this._repository);
 
  Future<Either<Failure,AuthUser>> call(NoParams params){
    return _repository.ensureSignedIn();
  }
}
