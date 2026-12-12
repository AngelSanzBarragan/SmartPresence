class Profesor {
  final int? id;
  final String nombre;
  final String departamento;
  final bool enElCentro;

  Profesor({
    this.id,
    required this.nombre,
    required this.departamento,
    required this.enElCentro,
  });

  factory Profesor.fromJson(Map<String, dynamic> json) {
    return Profesor(
      id: json['id'] is int ? json['id'] as int : null,
      nombre: (json['nombre'] ?? '').toString(),
      departamento: (json['departamento'] ?? '').toString(),
      enElCentro: json['enElCentro'] == true,
    );
  }
}