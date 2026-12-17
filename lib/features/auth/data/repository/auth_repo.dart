import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_clean_starter/core/error/exceptions.dart';

import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/auth/data/datasource/auth_datasrc.dart';
import 'package:flutter_clean_starter/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_clean_starter/features/auth/domain/repositories/auth_repository.dart';

class AuthRepo implements AuthRepository {
AuthRepo({required this.datasrc});
final AuthDatasrc datasrc;
@override
  Future<Either<Failure, AuthUser>> ensureSignedIn() async {
    
    try{
       final uid = await datasrc.ensureSignedIn();
       return right(AuthUser(uid: uid));
    } on FirebaseException catch(e){
           if (e.code == 'network-request-failed') {
        return const Left(
          NetworkFailure('Check your internet connection and try again.'),
        );
      }
      return left(ServerFailure(e.message ?? 'Authentication failed (${e.code}.)'));

    }on ServerException catch(e){
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    }
    catch(e){
           return Left(ServerFailure('Unexpected authentication error: $e'));
    }
  }
}