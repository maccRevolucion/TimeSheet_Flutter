# 📍 Timesheet - App de Control de Asistencias Mobile

Una aplicación móvil moderna diseñada para la gestión y registro de asistencias de empleados desde sus dispositivos móviles, eliminando la dependencia de un reloj checador físico mediante validaciones en tiempo real.

Este proyecto forma parte de mi **portafolio profesional** para demostrar la implementación de arquitecturas escalables, gestión de estado limpia y buenas prácticas en el desarrollo con **Flutter & Dart**.

---

## 🛠️ Arquitectura y Stack Tecnológico

El proyecto sigue los principios de **Clean Architecture** separando responsabilidades por capas (*Data, Domain, Presentation*) para garantizar mantenibilidad y facilitar las pruebas unitarias.

* **Framework:** [Flutter](https://flutter.dev/) (Channel stable, Dart 3)
* **Gestión de Estado:** [Riverpod](https://riverpod.dev/) (Inyección de dependencias reactiva y desacoplada)
* **Inmutabilidad y Modelos:** [Freezed](https://pub.dev/packages/freezed) + [JSON Serializable](https://pub.dev/packages/json_serializable)
* **Generación de Código:** `build_runner`
* **Capa de Red / API Client:** [Retrofit](https://pub.dev/packages/retrofit) + [Dio](https://pub.dev/packages/dio)
* **Persistencia Local:** [SharedPreferences](https://pub.dev/packages/shared_preferences) / [Sqflite](https://pub.dev/packages/sqflite)

---

## ✨ Características Principales

* 🕒 **Registro de Entrada/Salida:** Interfaz ágil para que el colaborador registre su jornada en segundos.
* 🛡️ **Validación de Datos:** Manejo de sesión de usuario y persistencia segura de estado local.
* 🌐 **Consumo de APIs REST:** Manejo estructurado de peticiones HTTP, manejo centralizado de errores y DTOs bien definidos.
* 🎨 **UI Adaptativa y Reactiva:** Diseño limpio respetando principios de Material Design.

---

## 🏗️ Estructura del Proyecto

```text
lib/
 ├── data/            # Implementación de repositorios, modelos (DTOs) y data sources
 │    ├── datasources/
 │    ├── models/
 │    └── repositories/
 ├── domain/          # Entidades de negocio, interfaces de repositorios y use cases
 │    ├── entities/
 │    └── repositories/
 └── presentation/    # Interfaz de usuario (Screens, Widgets) y Notifiers de Riverpod
      ├── providers/
      ├── screens/
      └── widgets/
```
## INSTALACION DEL PROYECTO


## 📱 Capturas de Pantalla

|                Menu Principal                |               Seleccionar Empleado                |                 Historial / Resumen                  |
|:--------------------------------------------:|:-------------------------------------------------:|:----------------------------------------------------:|
| <img src="screenshots/menu.png" width="250"> | <img src="screenshots/selecting.png" width="250"> | <img src="screenshots/after_select.png" width="250"> |

---
## 🚀 Instrucciones para Ejecutar el Proyecto

### Prerrequisitos
* Flutter SDK (3.2x o superior)
* Android SDK (API 21+)
* JDK 17 o superior

### Pasos de Instalación

1. Clonar el repositorio:
   git clone https://github.com/maccRevolucion/Timesheet_Flutter.git
   cd timesheet_clean

2. Obtener dependencias:
   flutter pub get

3. Generar archivos autogenerados (Freezed / Retrofit):
   dart run build_runner build --delete-conflicting-outputs

4. Ejecutar la aplicación:
   flutter run

---

## 👤 Autor

Desarrollado por Manuel — Sofware Application Developer.
* LinkedIn: [Manuel Cordero](https://linkedin.com/in/manuelcordero24)
* GitHub: [@maccRevolucion](https://github.com/maccRevolucion)