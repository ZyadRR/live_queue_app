
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/auth/domain/usecases/ensure_signed_in.dart';
import 'package:flutter_clean_starter/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {

  ensureSignedIn ensuredIn;
   AuthCubit({required this.ensuredIn}):super(const AuthInitial());
     Future<void>signInAnonymously() async {
      emit(AuthLoading());
      final result = await ensuredIn(const NoParams());
     result.fold(
         (failure)=> emit(Autherror(failure.message)),
         (user)=> emit(Authenticated(user: user))
     );
     }
}