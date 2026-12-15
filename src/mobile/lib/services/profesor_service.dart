import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profesor.dart';
 
class ProfesorService {
  static const String baseUrl = 'http://localhost:8080';
 
  // En false se conecta a tu API real de Spring Boot
  static const bool usarDatosDePrueba = false;
 
  Future<List<Profesor>> getProfesores() async {
    if (usarDatosDePrueba) {
      await Future.delayed(const Duration(milliseconds: 600));
      return [
        Profesor(id: 1, nombre: 'Laura', apellidos: 'Gómez', departamento: 'Informática', enElCentro: true),
        Profesor(id: 2, nombre: 'Carlos', apellidos: 'Pérez', departamento: 'Matemáticas', enElCentro: false),
        Profesor(id: 3, nombre: 'Marta', apellidos: 'Ruiz', departamento: 'Lengua', enElCentro: true),
        Profesor(id: 4, nombre: 'Jordi', apellidos: 'Puig', departamento: 'Física', enElCentro: false),
      ];
    }
 
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final response = await http
        .get(Uri.parse('$baseUrl/profesores?t=$timestamp'))
        .timeout(const Duration(seconds: 10));
 
    if (response.statusCode != 200) {
      throw Exception('El servidor respondió ${response.statusCode}');
    }
 
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final list = data is List ? data : (data['data'] as List? ?? []);
 
    return list
        .map((e) => Profesor.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}