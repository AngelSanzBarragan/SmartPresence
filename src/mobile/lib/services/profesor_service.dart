import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profesor.dart';

class ProfesorService {
  static const String baseUrl = 'http://localhost:3000';

  // Ponlo en false cuando la API esté lista
  static const bool usarDatosDePrueba = true;

  Future<List<Profesor>> getProfesores() async {
    if (usarDatosDePrueba) {
      await Future.delayed(const Duration(milliseconds: 600));
      return [
        Profesor(id: 1, nombre: 'Laura Gómez', departamento: 'Informática', enElCentro: true),
        Profesor(id: 2, nombre: 'Carlos Pérez', departamento: 'Matemáticas', enElCentro: false),
        Profesor(id: 3, nombre: 'Marta Ruiz', departamento: 'Lengua', enElCentro: true),
        Profesor(id: 4, nombre: 'Jordi Puig', departamento: 'Física', enElCentro: false),
      ];
    }

    final response = await http
        .get(Uri.parse('$baseUrl/profesores'))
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