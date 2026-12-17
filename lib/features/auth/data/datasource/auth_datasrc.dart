import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_clean_starter/core/error/exceptions.dart';

abstract class AuthDatasrc {
Future<String>ensureSignedIn();
}
class AuthDatasrcImpl implements AuthDatasrc{
  final FirebaseAuth firebase;
  AuthDatasrcImpl({required this.firebase});
  @override
  Future<String> ensureSignedIn() async {
   
    final exsistingUser = firebase.currentUser;
    if(exsistingUser!=null){
      return exsistingUser.uid;
    }
    final crerdintials = await firebase.signInAnonymously();
    final user  = crerdintials.user;
    if(user==null){
      throw const ServerException(
        message: 'Anonymous sign-in returned no user.',
      );
    }
    return user.uid;  
  }
} 