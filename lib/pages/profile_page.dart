import 'package:flutter/material.dart';
import 'package:registros_empleados/auth/auth_service.dart';
import 'package:registros_empleados/core/app_colors.dart';
import 'package:registros_empleados/core/buttons_style.dart';
import 'package:registros_empleados/core/text_styles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final authService = AuthService();
  final supabase = Supabase.instance.client;

  String regInOut = "";
  bool dentro = false;

  String? firstName;
  String? lastName;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUserProfile();
    loadStateFromDB();
  }

  Future<void> loadUserProfile() async {
    final userId = authService.getCurrantUsserId();
    if (userId == null) return;

    final response = await supabase
        .from('profiles')
        .select('first_name, last_name')
        .eq('id', userId)
        .single();

    setState(() {
      firstName = response['first_name'];
      lastName = response['last_name'];
      loading = false;
    });
  }

  Future<void> loadStateFromDB() async {
    final userId = authService.getCurrantUsserId();
    if (userId == null) return;

    final response = await supabase
        .from('estado_usuario')
        .select('dentro, reg_in_out')
        .eq('user_id', userId)
        .maybeSingle();

    if (response != null) {
      setState(() {
        dentro = response['dentro'] ?? false;
        regInOut = response['reg_in_out'] ?? "";
      });
    }
  }

  Future<void> saveStateToDB() async {
    final userId = authService.getCurrantUsserId();
    if (userId == null) return;

    await supabase.from('estado_usuario').upsert({
      'user_id': userId,
      'dentro': dentro,
      'reg_in_out': regInOut,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  void registerIn() async {
    final userId = authService.getCurrantUsserId();
    if (userId == null) return;

    final entrada = DateTime.now();
    final horaEntrada = "${entrada.hour.toString().padLeft(2, '0')}:${entrada.minute.toString().padLeft(2, '0')}";

    await supabase.from('fichajes').insert({
      'user_id': userId,
      'nombre': firstName,
      'apellidos': lastName,
      'dia': entrada.toIso8601String().substring(0, 10),
      'hora_entrada': horaEntrada,
    });

    setState(() {
      regInOut = "Entrada registrada: $horaEntrada";
      dentro = true;
    });

    await saveStateToDB();
  }

  void registerOut() async {
    final userId = authService.getCurrantUsserId();
    if (userId == null) return;

    final salida = DateTime.now();
    final horaSalida = "${salida.hour.toString().padLeft(2, '0')}:${salida.minute.toString().padLeft(2, '0')}";

    try {
      final response = await supabase
          .from('fichajes')
          .select('id, hora_entrada')
          .eq('user_id', userId)
          .eq('dia', salida.toIso8601String().substring(0, 10))
          .order('hora_entrada', ascending: false)
          .limit(1)
          .single();

      if (!mounted) return;

      final entradaStr = response['hora_entrada'];
      if (entradaStr == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se encontró una hora de entrada para hoy")),
        );
        return;
      }

      final fichajeId = response['id'];
      final entradaParts = entradaStr.split(':');
      final entradaDate = DateTime(
        salida.year,
        salida.month,
        salida.day,
        int.parse(entradaParts[0]),
        int.parse(entradaParts[1]),
      );

      final duracion = salida.difference(entradaDate);
      final horasTrabajadas = "${duracion.inHours}h ${duracion.inMinutes.remainder(60)}min";

      await supabase
          .from('fichajes')
          .update({
            'hora_salida': horaSalida,
            'horas_trabajadas': horasTrabajadas,
          })
          .eq('id', fichajeId);

      if (!mounted) return;

      setState(() {
        regInOut = "Salida registrada: $horaSalida";
        dentro = false;
      });

      await saveStateToDB();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al registrar salida: $e")),
      );
    }
  }

  void logOut() async {
    await authService.signOut();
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
          toolbarHeight: 70.h,
          automaticallyImplyLeading: false,
          title: Image.asset("assets/images/FormacionOrigen.jpeg", height: 60.h),
          backgroundColor: AppColors.primary,
          actions: [
            IconButton(
              onPressed: logOut,
              icon: Icon(Icons.logout, color: Colors.amberAccent, size: 25.sp),
            )
          ],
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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("¡BIENVENIDO!", style: TextStyles.mainText),
                    Text("$firstName $lastName", style: TextStyles.nameText),
                    SizedBox(height: 20.h),
                    Text(regInOut, style: TextStyles.formText),
                    SizedBox(height: 40.h),

                    // Botón Entrada
                    Padding(
                      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h),
                      child: SizedBox(
                        height: 70.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: dentro ? null : registerIn,
                          style: dentro ? BTNStyles.botonDisabled : BTNStyles.botonFinal,
                          child: Text("Registrar Hora de Entrada", style: TextStyles.btnText),
                        ),
                      ),
                    ),

                    // Botón Salida
                    Padding(
                      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 50.h),
                      child: SizedBox(
                        height: 70.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: dentro ? registerOut : null,
                          style: dentro ? BTNStyles.botonFinal : BTNStyles.botonDisabled,
                          child: Text("Registrar Hora de Salida", style: TextStyles.btnText),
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
}
