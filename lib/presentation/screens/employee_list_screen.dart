import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timesheet_clean/data/providers/employee_provider.dart';
import 'package:timesheet_clean/data/providers/storage_provider.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';

/// EmployeeListScreen - Equivalente a tu pantalla de lista de empleados
///
/// Incluye:
/// - Paginación infinita (scroll controller)
/// - Búsqueda con debounce
/// - Pull to refresh
class EmployeeListScreen extends ConsumerStatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  ConsumerState<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends ConsumerState<EmployeeListScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Cargar empleados al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(employeeListProvider.notifier).loadEmployees(refresh: true);
    });

    // Listener para paginación infinita
    _scrollController.addListener(_onScroll);

    // Listener para búsqueda con debounce
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_searchQuery.isNotEmpty) return; // No paginar durante búsqueda

    // Detectar cuando llegamos al 80% del scroll
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref.read(employeeListProvider.notifier).loadEmployees();
    }
  }

  void _onSearchChanged() {
    // Debounce simple (esperar 300ms)
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_searchController.text == _searchQuery) return;

      setState(() {
        _searchQuery = _searchController.text;
      });

      if (_searchQuery.isEmpty) {
        ref.read(searchProvider.notifier).clear();
      } else {
        ref.read(searchProvider.notifier).search(_searchQuery, 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final employeeListState = ref.watch(employeeListProvider);
    final searchState = ref.watch(searchProvider);
    final selectedEmployee = ref.watch(selectedEmployeeProvider);

    // Determinar qué lista mostrar
    final isSearching = _searchQuery.isNotEmpty;
    final employees = isSearching
        ? searchState.results
        : employeeListState.employees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Empleado'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar empleado...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                    ref.read(searchProvider.notifier).clear();
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          // Lista de empleados
          Expanded(
            child: _buildEmployeeList(
              employees: employees,
              isLoading: isSearching
                  ? searchState.isSearching
                  : employeeListState.isLoading,
              hasMore: !isSearching && employeeListState.hasMore,
              selectedEmployee: selectedEmployee,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeList({
    required List<EmployeeModel> employees,
    required bool isLoading,
    required bool hasMore,
    required EmployeeModel? selectedEmployee,
  }) {
    if (employees.isEmpty && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty
                  ? 'No hay empleados'
                  : 'No se encontraron resultados',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(employeeListProvider.notifier).loadEmployees(refresh: true);
      },
      child: ListView.builder(
        controller: _scrollController,
        itemCount: employees.length + (hasMore && !_searchQuery.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Mostrar loader al final si hay más páginas
          if (index == employees.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final employee = employees[index];
          final isSelected = selectedEmployee?.idEmpleado == employee.idEmpleado;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: isSelected ? 8 : 2,
            color: isSelected ? const Color(0xFF5BA67C).withOpacity(0.1) : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF5BA67C),
                child: Text(
                  employee.nombreCompleto.isNotEmpty
                      ? employee.nombreCompleto[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                employee.nombreCompleto,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (employee.departamentoStr != null && employee.departamentoStr!.isNotEmpty)
                    Text('Departamento: ${employee.departamentoStr}'),
                  if (employee.puestoStr != null && employee.puestoStr!.isNotEmpty)
                    Text('Puesto: ${employee.puestoStr}'),
                  if (employee.usuarioStr != null && employee.usuarioStr!.isNotEmpty)
                    Text('Usuario: ${employee.usuarioStr}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Color(0xFF5BA67C))
                  : null,
              onTap: () => _selectEmployee(employee),
            ),
          );
        },
      ),
    );
  }

  void _selectEmployee(EmployeeModel employee) async {
    print('👤 Empleado seleccionado: ${employee.nombreCompleto}');

    // Actualizar provider
    ref.read(selectedEmployeeProvider.notifier).state = employee;

    // Guardar en storage
    await ref.read(storageServiceProvider).saveSelectedEmployee(employee);

    // Mostrar confirmación
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Seleccionado: ${employee.nombreCompleto}'),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFF5BA67C),
        ),
      );

      // Volver a la pantalla anterior
      Navigator.pop(context);
    }
  }
}