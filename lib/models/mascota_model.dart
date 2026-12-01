class Mascota {
  final String id;
  final String nombre;
  final String especie;
  final int edad;
  final String tamano;
  final String rutaImagen;
  final String descripcion;
  final String actividad;
  final String espacio;
  final String tiempoCuidados;
  final String experiencia;

  const Mascota({
    required this.id,
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.tamano,
    required this.rutaImagen,
    required this.descripcion,
    required this.actividad,
    required this.espacio,
    required this.tiempoCuidados,
    this.experiencia = 'basica',
  });

  factory Mascota.fromMap(String id, Map<String, dynamic> datos) => Mascota(
    id: id,
    nombre: datos['nombre'] as String,
    especie: datos['especie'] as String,
    edad: datos['edad'] as int,
    tamano: datos['tamano'] as String,
    rutaImagen: datos['rutaImagen'] as String,
    descripcion: datos['descripcion'] as String,
    actividad: datos['actividad'] as String,
    espacio: datos['espacio'] as String,
    tiempoCuidados: datos['tiempoCuidados'] as String,
    experiencia: datos['experiencia'] as String? ?? 'basica',
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'especie': especie,
    'edad': edad,
    'tamano': tamano,
    'rutaImagen': rutaImagen,
    'descripcion': descripcion,
    'actividad': actividad,
    'espacio': espacio,
    'tiempoCuidados': tiempoCuidados,
    'experiencia': experiencia,
  };
}
