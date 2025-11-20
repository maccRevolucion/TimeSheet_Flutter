import 'package:dio/dio.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';
import 'package:timesheet_clean/data/models/api_response.dart';
import 'package:timesheet_clean/data/datasource/remote/api_service.dart';

class EmployeeRepository {
  final ApiService _apiService;

  static const int maxItems = 10;
  static const int prefetchDistance = 3;

  EmployeeRepository(this._apiService);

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

  Future<ApiResponse> postAttendance(int employeeId) async {
    try {
      print('📝 Registrando asistencia para empleado ID: $employeeId');
      final response = await _apiService.postAttendance(employeeId);
      print('✅ Asistencia registrada: ${response.message}');
      return response;
    } on DioException catch (e) {
      print('❌ Error al registrar asistencia: ${e.message}');

      if (e.response != null && e.response!.data != null) {
        try {
          final errorResponse = ApiResponse.fromJson(e.response!.data);
          print('⚠️ Error del servidor: ${errorResponse.message}');
          return errorResponse;
        } catch (_) {
          // Error generico
        }
      }

      rethrow;
    } catch (e) {
      print('❌ Error inesperado al registrar: $e');
      rethrow;
    }
  }

  void _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('⏱️ Timeout de conexión');
        break;
      case DioExceptionType.badResponse:
        print('📄 Respuesta del servidor: ${error.response?.statusCode}');
        break;
      case DioExceptionType.cancel:
        break;
      case DioExceptionType.unknown:
        break;
      default:
        print('❓ Error no manejado');
    }
  }
}