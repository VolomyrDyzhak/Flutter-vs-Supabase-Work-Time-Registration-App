import 'package:flutter/material.dart';
import 'package:registros_empleados/auth/auth_service.dart';
import 'package:registros_empleados/core/app_colors.dart';
import 'package:registros_empleados/core/buttons_style.dart';
import 'package:registros_empleados/core/text_styles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final authService = AuthService();
  final supabase = Supabase.instance.client;

  bool ocultarContrasena = true;
  bool ocultarContrasena2 = true;
  bool showConfirmError = false;

  final _emailController = TextEditingController();
  final _fNameController = TextEditingController();
  final _sNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final firstName = _fNameController.text.trim();
    final lastName = _sNameController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Por favor, completa todos los campos",
            style: TextStyles.errorText,
          ),
        ),
      );
      return;
    }

    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Introduce un email válido",
            style: TextStyles.errorText,
          ),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      setState(() => showConfirmError = true);
      return;
    }

    try {
      final response = await authService.signUpWhithEmailPassword(
        email,
        password,
      );
      final userId = response.user?.id;

      if (userId != null) {
        await saveUserProfile(userId, email, firstName, lastName, phone);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error al registrar: $e",
              style: TextStyles.errorText,
            ),
          ),
        );
        debugPrint("Error en registro: $e");
      }
    }
  }

  Future<void> saveUserProfile(
    String userId,
    String email,
    String firstName,
    String lastName,
    String phone,
  ) async {
    await supabase.from('profiles').insert({
      'id': userId,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
    });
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
          automaticallyImplyLeading: true,
          title: Image.asset(
            "assets/images/FormacionOrigen.jpeg",
            height: 60.h,
          ),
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
                    Padding(
                      padding: EdgeInsets.all(40.w),
                      child: Text("Registro", style: TextStyles.mainText),
                    ),
                    _buildTextField(_emailController, " Tu Email", Icons.email),
                    _buildTextField(
                      _fNameController,
                      "Tu Nombre",
                      Icons.person,
                    ),
                    _buildTextField(
                      _sNameController,
                      "Tus Apellidos",
                      Icons.person,
                    ),
                    _buildTextField(
                      _phoneController,
                      "Número de Teléfono",
                      Icons.phone,
                    ),
                    _buildPasswordField(
                      _passwordController,
                      "Tu Contraseña",
                      ocultarContrasena,
                      () {
                        setState(() => ocultarContrasena = !ocultarContrasena);
                      },
                    ),
                    _buildPasswordField(
                      _confirmPasswordController,
                      "Confirmar Contraseña",
                      ocultarContrasena2,
                      () {
                        setState(
                          () => ocultarContrasena2 = !ocultarContrasena2,
                        );
                      },
                    ),
                    if (showConfirmError)
                      Padding(
                        padding: EdgeInsets.only(left: 25.w, top: 4.h),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.red, size: 16.sp),
                            SizedBox(width: 6.w),
                            Text(
                              "Las contraseñas no coinciden",
                              style: TextStyles.errorText,
                            ),
                          ],
                        ),
                      ),

                    SizedBox(height: 100.h),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 16.w,
                        right: 16.w,
                        bottom: 50.h,
                      ),
                      child: SizedBox(
                        height: 70.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: signUp,
                          style: BTNStyles.botonFinal,
                          child: Text(
                            "Crear Cuenta",
                            style: TextStyles.btnText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  //FUNCION PARA REUTILIZAR TEXTFEELD
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 10.h),
      child: TextField(
        controller: controller,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyles.formText,
          prefixIcon: Icon(icon, size: 20.sp),
        ),
      ),
    );
  }

  //FUNCION REUTILIZAR TEXTFIELD CONTRASEÑA
  Widget _buildPasswordField(
    TextEditingController controller,
    String label,
    bool obscure,
    VoidCallback toggle,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 10.h),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: TextStyle(fontSize: 16.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyles.formText,
          prefixIcon: Icon(Icons.password, size: 20.sp),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off : Icons.visibility,
              size: 32.sp,
            ),
            onPressed: toggle,
          ),
        ),
      ),
    );
  }
}
