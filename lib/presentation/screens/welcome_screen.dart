import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timesheet_clean/data/providers/employee_provider.dart';
import 'package:timesheet_clean/data/providers/storage_provider.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';
import 'package:timesheet_clean/presentation/screens/employee_list_screen.dart';

/// WelcomeScreen - Equivalente a tu WelcomeScreen.kt
///
/// ConsumerStatefulWidget = Composable + ViewModel observer
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {

  @override
  void initState() {
    super.initState();
    // Limpiar historial viejo al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(storageServiceProvider).clearOldAttendanceIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Observar el empleado seleccionado (como collectAsState en Compose)
    final selectedEmployee = ref.watch(selectedEmployeeProvider);

    // Observar último empleado checado
    final lastChecked = ref.watch(lastCheckedEmployeeProvider);

    // Observar historial del día
    final todayHistory = ref.watch(todayAttendanceProvider);

    // Observar el resultado de asistencia (para mostrar SnackBar)
    final attendanceResult = ref.watch(attendanceProvider);

    // Escuchar cambios en attendanceResult para mostrar SnackBar
    ref.listen<AsyncValue<dynamic>>(attendanceProvider, (previous, next) {
      next.whenOrNull(
        data: (response) {
          if (response != null && mounted) {
            final message = _getAttendanceMessage(response);
            final isSuccess = response.success == true ||
                response.message.toLowerCase() == 'success';

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                duration: const Duration(seconds: 2),
                backgroundColor: isSuccess ? Colors.green : Colors.orange,
              ),
            );

            // Limpiar el resultado y refrescar historial
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                ref.read(attendanceProvider.notifier).clear();
                ref.invalidate(todayAttendanceProvider);
              }
            });
          }
        },
        error: (error, stack) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${error.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Título con nombre del empleado seleccionado
              Text(
                selectedEmployee?.nombreCompleto ??
                    'Selecciona un empleado para empezar!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),

              // Botón Buscar Empleado
              SizedBox(
                width: 350,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EmployeeListScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar Empleado'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 10,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Botón Checar Asistencia
              SizedBox(
                width: 250,
                child: ElevatedButton.icon(
                  onPressed: selectedEmployee != null
                      ? () => _checkAttendance(ref, selectedEmployee)
                      : null,
                  icon: attendanceResult.isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.check),
                  label: const Text('Checar Asistencia'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5BA67C),
                    foregroundColor: Colors.white,
                    elevation: 10,
                    disabledBackgroundColor: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Última asistencia
              if (lastChecked != null)
                Text(
                  'Última asistencia: ${lastChecked['employee'].nombreCompleto} a las ${lastChecked['time']}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF616161),
                  ),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 24),

              // Título del historial
              const Text(
                'Historial de hoy:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Lista del historial
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: todayHistory.isEmpty
                      ? const Center(
                    child: Text(
                      'No hay registros hoy',
                      style: TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: todayHistory.length,
                    itemBuilder: (context, index) {
                      final record = todayHistory[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                record.employeeName,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text(
                              record.time,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF616161),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkAttendance(WidgetRef ref, EmployeeModel employee) {
    if (employee.idEmpleado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: ID de empleado inválido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    print('🚀 Checando asistencia para: ${employee.nombreCompleto}');
    ref.read(attendanceProvider.notifier).postAttendance(employee.idEmpleado!);
  }

  String _getAttendanceMessage(dynamic response) {
    // Verificar múltiples formas de éxito
    final isSuccess = response.success == true ||
        response.message.toLowerCase() == 'success';

    if (isSuccess) {
      return 'Éxito al registrar asistencia';
    } else if (response.message.toLowerCase().contains('asistencia ya')) {
      return 'Asistencia ya registrada';
    } else {
      return response.message;
    }
  }
}