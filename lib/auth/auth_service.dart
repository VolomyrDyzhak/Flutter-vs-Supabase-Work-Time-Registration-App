import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  

  //Sign in with email and pass
  Future<AuthResponse>signInWhithEmailPassword( String email, String password)async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
      );
  }

  //Sign up with email and pass
  Future<AuthResponse>signUpWhithEmailPassword(  String email, String password )async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      );
  }

  //Sign out 
  Future<void>signOut()async {
   await _supabase.auth.signOut();
  }

  //Get user Email 
  String? getCurrantUsserEmail(){
    final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user?.email;
  }

  getCurrantUsserId() {
     final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user?.id;
  }
}