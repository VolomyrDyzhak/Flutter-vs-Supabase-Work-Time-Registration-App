/* 

   AUTH GATE - This will continuously listen for auth state changes 
   ----------------------------------------------------------------
   unauthenticated -> Login
   authenticated -> Profile Page 

*/


import 'package:flutter/material.dart';
import 'package:registros_empleados/pages/login_page.dart';
import 'package:registros_empleados/pages/profile_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      //Listen tu autj state changes
      
      stream: Supabase.instance.client.auth.onAuthStateChange, 
      builder:(context, snapshot){
        //Loading..
        if(snapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(
            body: Center(child:CircularProgressIndicator()),
          );
        }


        //Check if there is valid session currently
        final session = snapshot.hasData ? snapshot.data!.session : null;

        if(session != null){
          return const ProfilePage();
        }else{
          return const LoginPage();
        }


      }
      );
  }
}