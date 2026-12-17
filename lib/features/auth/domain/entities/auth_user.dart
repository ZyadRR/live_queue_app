
import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
 final String uid;
 const AuthUser({required this.uid});

@override
  List<Object?> get props => [uid];
}