import 'package:flutter/material.dart';

class EmployeeModel {
  final int? idEmpleado;
  final int? idArea;
  final int? idDepartamento;
  final int? idSubarea;
  final int? idPuesto;
  final int? idCedis;
  final dynamic claveContable;
  final dynamic nombre;
  final dynamic apellidoPaterno;
  final dynamic apellidoMaterno;
  final dynamic calle;
  final dynamic numero;
  final dynamic colonia;
  final dynamic ciudad;
  final dynamic estado;
  final dynamic codigoPostal;
  final dynamic correo;
  final dynamic telefono;
  final dynamic rfc;
  final dynamic curp;
  final dynamic imss;
  final dynamic idTipoEmpleado;
  final dynamic usuario;
  final dynamic contrasenia;
  final double? limiteCredito;
  final dynamic fechaRegistro;
  final dynamic fechaModifico;
  final int? usuarioRegistro;
  final int? usuarioModifico;
  final bool? activo;
  final dynamic entradaMatutina;
  final dynamic entradaVespertina;
  final int? idEmpresa;
  final dynamic puesto;
  final dynamic cedis;
  final dynamic area;
  final dynamic departamento;
  final String nombreCompleto;
  final int? huella;

  EmployeeModel({
    this.idEmpleado,
    this.idArea,
    this.idDepartamento,
    this.idSubarea,
    this.idPuesto,
    this.idCedis,
    this.claveContable,
    this.nombre,
    this.apellidoPaterno,
    this.apellidoMaterno,
    this.calle,
    this.numero,
    this.colonia,
    this.ciudad,
    this.estado,
    this.codigoPostal,
    this.correo,
    this.telefono,
    this.rfc,
    this.curp,
    this.imss,
    this.idTipoEmpleado,
    this.usuario,
    this.contrasenia,
    this.limiteCredito,
    this.fechaRegistro,
    this.fechaModifico,
    this.usuarioRegistro,
    this.usuarioModifico,
    this.activo,
    this.entradaMatutina,
    this.entradaVespertina,
    this.idEmpresa,
    this.puesto,
    this.cedis,
    this.area,
    this.departamento,
    this.nombreCompleto = '',
    this.huella,
  });

  /// Parser manual que NUNCA falla
  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      idEmpleado: _parseInt(json['id_empleado']),
      idArea: _parseInt(json['id_area']),
      idDepartamento: _parseInt(json['id_departamento']),
      idSubarea: _parseInt(json['id_subarea']),
      idPuesto: _parseInt(json['id_puesto']),
      idCedis: _parseInt(json['id_cedis']),
      claveContable: json['clave_contable'],
      nombre: json['nombre'],
      apellidoPaterno: json['apellido_paterno'],
      apellidoMaterno: json['apellido_materno'],
      calle: json['calle'],
      numero: json['numero'],
      colonia: json['colonia'],
      ciudad: json['ciudad'],
      estado: json['estado'],
      codigoPostal: json['codigo_postal'],
      correo: json['correo'],
      telefono: json['telefono'],
      rfc: json['rfc'],
      curp: json['curp'],
      imss: json['imss'],
      idTipoEmpleado: json['id_tipo_empleado'],
      usuario: json['usuario'],
      contrasenia: json['contrasenia'],
      limiteCredito: _parseDouble(json['limite_credito']),
      fechaRegistro: json['fecha_registro'],
      fechaModifico: json['fecha_modifico'],
      usuarioRegistro: _parseInt(json['usuario_registro']),
      usuarioModifico: _parseInt(json['usuario_modifico']),
      activo: _parseBool(json['activo']),
      entradaMatutina: json['entrada_matutina'],
      entradaVespertina: json['entrada_vespertina'],
      idEmpresa: _parseInt(json['id_empresa']),
      puesto: json['puesto'],
      cedis: json['cedis'],
      area: json['area'],
      departamento: json['departamento'],
      nombreCompleto: json['nombre_completo'] ?? '',
      huella: _parseInt(json['huella']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_empleado': idEmpleado,
      'id_area': idArea,
      'id_departamento': idDepartamento,
      'id_subarea': idSubarea,
      'id_puesto': idPuesto,
      'id_cedis': idCedis,
      'clave_contable': claveContable,
      'nombre': nombre,
      'apellido_paterno': apellidoPaterno,
      'apellido_materno': apellidoMaterno,
      'calle': calle,
      'numero': numero,
      'colonia': colonia,
      'ciudad': ciudad,
      'estado': estado,
      'codigo_postal': codigoPostal,
      'correo': correo,
      'telefono': telefono,
      'rfc': rfc,
      'curp': curp,
      'imss': imss,
      'id_tipo_empleado': idTipoEmpleado,
      'usuario': usuario,
      'contrasenia': contrasenia,
      'limite_credito': limiteCredito,
      'fecha_registro': fechaRegistro,
      'fecha_modifico': fechaModifico,
      'usuario_registro': usuarioRegistro,
      'usuario_modifico': usuarioModifico,
      'activo': activo,
      'entrada_matutina': entradaMatutina,
      'entrada_vespertina': entradaVespertina,
      'id_empresa': idEmpresa,
      'puesto': puesto,
      'cedis': cedis,
      'area': area,
      'departamento': departamento,
      'nombre_completo': nombreCompleto,
      'huella': huella,
    };
  }

  /// Parsers seguros que NUNCA lanzan excepciones
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }

  /// Getters seguros para strings
  String? get nombreStr => nombre?.toString();
  String? get apellidoPaternoStr => apellidoPaterno?.toString();
  String? get apellidoMaternoStr => apellidoMaterno?.toString();
  String? get puestoStr => puesto?.toString();
  String? get departamentoStr => departamento?.toString();
  String? get usuarioStr => usuario?.toString();
  String? get areaStr => area?.toString();
  String? get cedisStr => cedis?.toString();
}

/// AttendanceRecord
class AttendanceRecord {
  final int employeeId;
  final String employeeName;
  final String time;
  final AttendanceStatus status;

  AttendanceRecord({
    required this.employeeId,
    required this.employeeName,
    required this.time,
    this.status = AttendanceStatus.success,
  });

  Map<String, dynamic> toJson() => {
    'employeeId': employeeId,
    'employeeName': employeeName,
    'time': time,
    'status': status.name,
  };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];

    AttendanceStatus parsedStatus;

    if (rawStatus is String) {
      parsedStatus = AttendanceStatus.values.firstWhere(
            (e) => e.name == rawStatus,
        orElse: () => AttendanceStatus.success,
      );
    } else {
      parsedStatus = AttendanceStatus.success;
    }

    return AttendanceRecord(
      employeeId: json['employeeId'] as int? ?? 0,
      employeeName: json['employeeName'] as String? ?? 'Empleado desconocido',
      time: json['time'] as String? ?? '',
      status: parsedStatus,
    );
  }
}

// Enum para los diferentes estados
enum AttendanceStatus {
  success,      // ✓ Palomita - Registro exitoso
  alreadyChecked, // 🕐 Reloj - Ya había checado
  error,        // ✗ X - Error al registrar
}

extension AttendanceStatusExtension on AttendanceStatus {
  IconData get icon {
    switch (this) {
      case AttendanceStatus.success:
        return Icons.check_circle;
      case AttendanceStatus.alreadyChecked:
        return Icons.access_time;
      case AttendanceStatus.error:
        return Icons.cancel;
    }
  }

  Color get color {
    switch (this) {
      case AttendanceStatus.success:
        return Colors.green;
      case AttendanceStatus.alreadyChecked:
        return Colors.orange;
      case AttendanceStatus.error:
        return Colors.red;
    }
  }

  String get label {
    switch (this) {
      case AttendanceStatus.success:
        return 'Registrado';
      case AttendanceStatus.alreadyChecked:
        return 'Ya checado';
      case AttendanceStatus.error:
        return 'Error';
    }
  }
}