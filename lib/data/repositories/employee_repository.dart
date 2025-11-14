import 'package:dio/dio.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';
import 'package:timesheet_clean/data/models/api_response.dart';
import 'package:timesheet_clean/data/datasource/remote/api_service.dart';

/// Repository - Equivalente a tu EmployeeRepository.kt
///
/// En Flutter no usamos Paging3 library, manejamos la paginación manualmente
/// con scroll controllers. Es más simple y tienes más control.
class EmployeeRepository {
  final ApiService _apiService;

  // Constantes de paginación (igual que en Kotlin)
  static const int maxItems = 10;
  static const int prefetchDistance = 3;

  EmployeeRepository(this._apiService);

  /// GET todos los empleados con paginación
  /// En lugar de Flow<PagingData>, retornamos Future<ApiResponseEmployee>
  Future<ApiResponseEmployee> getAllEmployees(int page) async {
    try {
      print('🔄 Cargando empleados - Página: $page');
      final response = await _apiService.getEmployees(page);
      print('✅ Empleados cargados: ${response.data.length}');
      return response;
    } on DioException catch (e) {
      print('❌ Error de red: ${e.message}');
      _handleDioError(e);
      rethrow;
    } catch (e) {
      print('❌ Error inesperado: $e');
      rethrow;
    }
  }

  /// Búsqueda de empleados por nombre
  Future<ApiResponseEmployee> searchEmployeesByName(
      String name,
      int cedisId,
      ) async {
    try {
      print('🔍 Buscando empleado: $name en cedis: $cedisId');
      final response = await _apiService.searchEmployeeByName(name, cedisId);
      print('✅ Resultados encontrados: ${response.data.length}');
      return response;
    } on DioException catch (e) {
      print('❌ Error en búsqueda: ${e.message}');
      _handleDioError(e);
      rethrow;
    } catch (e) {
      print('❌ Error inesperado en búsqueda: $e');
      rethrow;
    }
  }

  /// POST asistencia
  Future<ApiResponse> postAttendance(int employeeId) async {
    try {
      print('📝 Registrando asistencia para empleado ID: $employeeId');
      final response = await _apiService.postAttendance(employeeId);
      print('✅ Asistencia registrada: ${response.message}');
      return response;
    } on DioException catch (e) {
      print('❌ Error al registrar asistencia: ${e.message}');

      // Intentar parsear el error como ApiResponse (igual que en tu Kotlin)
      if (e.response != null && e.response!.data != null) {
        try {
          final errorResponse = ApiResponse.fromJson(e.response!.data);
          print('⚠️ Error del servidor: ${errorResponse.message}');
          return errorResponse;
        } catch (_) {
          // Si no se puede parsear, crear un error genérico
        }
      }

      rethrow;
    } catch (e) {
      print('❌ Error inesperado al registrar: $e');
      rethrow;
    }
  }

  /// Manejo de errores de Dio (equivalente a manejo de HttpException en Kotlin)
  void _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('⏱️ Timeout de conexión');
        break;
      case DioExceptionType.badResponse:
        print('📄 Respuesta del servidor: ${error.response?.statusCode}');
        print('📄 Data: ${error.response?.data}');
        break;
      case DioExceptionType.cancel:
        print('🚫 Petición cancelada');
        break;
      case DioExceptionType.unknown:
        print('🔌 Error de red desconocido');
        break;
      default:
        print('❓ Error no manejado');
    }
  }
}