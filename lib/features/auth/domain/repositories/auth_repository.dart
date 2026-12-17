import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  Future<Either<Failure,AuthUser>> ensureSignedIn();
}