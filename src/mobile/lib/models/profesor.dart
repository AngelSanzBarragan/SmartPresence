class Profesor {
  final int? id;
  final String nombre;
  final String apellidos;
  final String departamento;
  final bool enElCentro;

  Profesor({
    this.id,
    required this.nombre,
    this.apellidos = '',
    required this.departamento,
    required this.enElCentro,
  });

  String get nombreCompleto => '$nombre $apellidos'.trim();

  factory Profesor.fromJson(Map<String, dynamic> json) {
    return Profesor(
      id: json['id'] is int ? json['id'] as int : null,
      nombre: (json['nombre'] ?? '').toString(),
      apellidos: (json['apellidos'] ?? '').toString(),
      departamento: (json['departamento'] ?? '').toString(),
      enElCentro: json['enElCentro'] == true,
    );
  }
}