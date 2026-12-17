import 'package:equatable/equatable.dart';
import 'package:flutter_clean_starter/features/auth/domain/entities/auth_user.dart';

abstract class AuthState extends Equatable {
  const AuthState();
   @override
  List<Object?> get props => [];
}
class AuthInitial extends AuthState{
  const AuthInitial();
}
class AuthLoading extends AuthState{
  const AuthLoading();
}
class Authenticated extends AuthState{
  final AuthUser user; 
  const Authenticated({required this.user});
    @override
  List<Object?> get props => [user];
}
class Autherror extends AuthState{
  final String msg;
const Autherror(this.msg);
  @override
  List<Object?> get props => [msg];
}
