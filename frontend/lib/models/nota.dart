class Nota {
  final int id;
  final String titulo;
  final String descripcion;
  final String etiqueta;
  bool archivada;
  final String fechaDesde;
  final String fechaHasta;

  Nota({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.etiqueta,
    required this.archivada,
    this.fechaDesde = '',
    this.fechaHasta = '',
  });

  factory Nota.fromJson(Map<String, dynamic> json) {
    return Nota(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'] ?? '',
      etiqueta: json['etiqueta'] ?? 'General',
      archivada: json['archivada'] ?? false,
      fechaDesde: json['fechaDesde'] ?? '',
      fechaHasta: json['fechaHasta'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "titulo": titulo,
    "descripcion": descripcion,
    "etiqueta": etiqueta,
    "archivada": archivada,
    "fechaDesde": fechaDesde,
    "fechaHasta": fechaHasta,
  };
}