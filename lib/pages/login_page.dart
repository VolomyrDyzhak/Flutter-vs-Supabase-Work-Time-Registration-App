import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:registros_empleados/auth/auth_service.dart';
import 'package:registros_empleados/core/app_colors.dart';
import 'package:registros_empleados/core/buttons_style.dart';
import 'package:registros_empleados/core/text_styles.dart';
import 'package:registros_empleados/pages/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final authService = AuthService();

  bool ocultarContrasena = true;
  bool showPasswordError = false;

  final _emailController = TextEditingController();
  final _passwordControlldr = TextEditingController();

  void login() async {
    final email = _emailController.text;
    final password = _passwordControlldr.text;

    try {
      await authService.signInWhithEmailPassword(email, password);
      setState(() => showPasswordError = false);
    } catch (e) {
      if (mounted) {
        setState(() => showPasswordError = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.complementary],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 80.h,
          automaticallyImplyLeading: false,
          title: Image.asset("assets/images/FormacionOrigen.jpeg", height: 60.h),
          backgroundColor: AppColors.primary,
        ),
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(28.0.w),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.secondary,
                    AppColors.yellow,
                    AppColors.complementary,
                  ],
                ),
              ),
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.only(top: 50.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título
                    Padding(
                      padding: EdgeInsets.all(40.w),
                      child: Text("Iniciar Sesión", style: TextStyles.mainText),
                    ),

                    // Campo Email
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: TextField(
                        controller: _emailController,
                        style: TextStyle(fontSize: 16.sp),
                        decoration: InputDecoration(
                          labelText: "Tu Email",
                          labelStyle: TextStyles.formText,
                          prefixIcon: Icon(Icons.person, size: 20.sp),
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Campo Contraseña
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: TextField(
                        controller: _passwordControlldr,
                        style: TextStyle(fontSize: 16.sp),
                        obscureText: ocultarContrasena,
                        decoration: InputDecoration(
                          labelText: "Tu Contraseña",
                          labelStyle: TextStyles.formText,
                          prefixIcon: Icon(Icons.password, size: 20.sp),
                          suffixIcon: IconButton(
                            icon: Icon(
                              ocultarContrasena ? Icons.visibility_off : Icons.visibility,
                              size: 32.sp,
                            ),
                            onPressed: () {
                              setState(() {
                                ocultarContrasena = !ocultarContrasena;
                              });
                            },
                          ),
                        ),
                      ),
                    ),

                    // Mensaje de error
                    if (showPasswordError)
                      Padding(
                        padding: EdgeInsets.only(left: 25.w, top: 4.h),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.red, size: 16.sp),
                            SizedBox(width: 6.w),
                            Text("Contraseña o correo incorrectos", style: TextStyles.errorText),
                          ],
                        ),
                      ),

                    SizedBox(height: 100.h),

                    // Botón Iniciar sesión
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: SizedBox(
                        height: 70.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: login,
                          style: BTNStyles.botonFinal,
                          child: Text("Iniciar sesión", style: TextStyles.btnText),
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Botón Crear cuenta
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: SizedBox(
                        height: 70.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RegisterPage()),
                            );
                          },
                          style: BTNStyles.botonCol1,
                          child: Text("Crear Cuenta", style: TextStyles.btnText),
                        ),
                      ),
                    ),
                      SizedBox(height: 20.h),

                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
