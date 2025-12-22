import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:Timesheet/data/providers/employee_provider.dart';
import 'package:Timesheet/data/providers/storage_provider.dart';
import 'package:Timesheet/data/models/employee_model.dart';
import 'package:Timesheet/presentation/screens/employee_list_screen.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(storageServiceProvider).clearOldAttendanceIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedEmployee = ref.watch(selectedEmployeeProvider);
    final lastChecked = ref.watch(lastCheckedEmployeeProvider);
    final todayHistory = ref.watch(todayAttendanceProvider);
    final attendanceResult = ref.watch(attendanceProvider);

    ref.listen<AsyncValue<dynamic>>(attendanceProvider, (previous, next) {
      next.whenOrNull(
        data: (response) {
          if (response != null && mounted) {
            final message = _getAttendanceMessage(response);
            final isSuccess = response.success == true ||
                response.message.toLowerCase() == 'success';
            final isAlreadyChecked = response.message.toLowerCase().contains('asistencia ya');

            // Determinar el estatus
            final status = isSuccess
                ? AttendanceStatus.success
                : isAlreadyChecked
                ? AttendanceStatus.alreadyChecked
                : AttendanceStatus.error;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                duration: const Duration(seconds: 2),
                backgroundColor: status.color,
              ),
            );

            // Agregar al historial con estatus
            final currentTime = _getCurrentTime();
            if (selectedEmployee != null) {
              ref.read(storageServiceProvider).addToTodayAttendance(
                selectedEmployee,
                currentTime,
                status,
              );
            }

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

            // Agregar al historial como error
            final currentTime = _getCurrentTime();
            if (selectedEmployee != null) {
              ref.read(storageServiceProvider).addToTodayAttendance(
                selectedEmployee,
                currentTime,
                AttendanceStatus.error,
              );
              ref.invalidate(todayAttendanceProvider);
            }
          }
        },
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SafeArea(
        child: Column(
          children: [
            // Sección superior con botones (tamaño fijo)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 40), // Espaciado superior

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
                    child: FilledButton.icon(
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
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white
                      ),
                    ),
                  ),

              const SizedBox(height: 6),

                  // Botón Checar Asistencia
                  SizedBox(
                    width: 250,
                    child: OutlinedButton.icon(
                      onPressed: selectedEmployee != null
                          ? () => _checkAttendance(ref, selectedEmployee)
                          : null,
                      icon: attendanceResult.isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.green,
                        ),
                      )
                          : const Icon(Icons.check),
                      label: const Text('Checar Asistencia'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green, width: 2),
                        disabledForegroundColor: Colors.grey,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Última asistencia
                  if (lastChecked != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, size: 18, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Última: ${lastChecked['employee'].nombreCompleto} a las ${lastChecked['time']}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.blue[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Título del historial con contador
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Historial de hoy:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${todayHistory.length}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Sección del historial (expandible - toma todo el espacio restante)
            Expanded(
              child: todayHistory.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No hay asistencias hoy',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: todayHistory.length,
                itemBuilder: (context, index) {
                  final record = todayHistory[index];
                  return _buildAttendanceCard(record, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para cada tarjeta de asistencia
  Widget _buildAttendanceCard(AttendanceRecord record, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: record.status.color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Número de registro
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Información del empleado
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.employeeName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        record.time,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Estatus con icono
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: record.status.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    record.status.icon,
                    color: record.status.color,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    record.status.label,
                    style: TextStyle(
                      color: record.status.color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
    ref.read(attendanceProvider.notifier).postAttendance(employee.idEmpleado!);
  }

  String _getAttendanceMessage(dynamic response) {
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

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}