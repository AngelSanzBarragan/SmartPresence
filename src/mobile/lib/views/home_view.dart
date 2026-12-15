import 'package:flutter/material.dart';
import '../models/profesor.dart';
import '../services/auth_service.dart';
import '../services/profesor_service.dart';
import 'login_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _profesorService = ProfesorService();
  final _authService = AuthService();

  List<Profesor> _profesores = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProfesores();
  }

  Future<void> _cargarProfesores({bool mostrarAviso = false}) async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final lista = await _profesorService.getProfesores();
      if (!mounted) return;
      setState(() {
        _profesores = lista;
        _cargando = false;
      });
      if (mostrarAviso) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Estado actualizado'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profesores'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _cargando ? null : () => _cargarProfesores(mostrarAviso: true),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
        bottom: _cargando
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () => _cargarProfesores(mostrarAviso: true),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_cargando && _profesores.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _profesores.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          const Icon(Icons.cloud_off, size: 64),
          const SizedBox(height: 16),
          const Text(
            'No se pudo conectar con el servidor',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: () => _cargarProfesores(),
              child: const Text('Reintentar'),
            ),
          ),
        ],
      );
    }

    if (_profesores.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: Text('No hay profesores registrados')),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _profesores.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final p = _profesores[i];
        return ListTile(
          leading: CircleAvatar(
            radius: 10,
            backgroundColor: p.enElCentro ? Colors.green : Colors.red,
          ),
          title: Text(p.nombreCompleto),
          subtitle: Text(p.departamento),
          trailing: Text(
            p.enElCentro ? 'En el centro' : 'Fuera',
            style: TextStyle(
              color: p.enElCentro ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}