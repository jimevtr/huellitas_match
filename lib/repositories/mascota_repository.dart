import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:huellitas_match/models/mascota_model.dart';

class MascotaRepository {
  const MascotaRepository({this.firestore});

  final FirebaseFirestore? firestore;

  List<Mascota> obtenerMascotas() => List.of(mascotasDemo);

  CollectionReference<Map<String, dynamic>> get _mascotas =>
      firestore!.collection('mascotas');

  Stream<List<Mascota>> observarMascotas() {
    if (firestore == null) return Stream.value(obtenerMascotas());

    return _mascotas.snapshots().map(
      (consulta) => consulta.docs
          .map((doc) => Mascota.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> crearMascota(Mascota mascota) async {
    await _mascotas.add(mascota.toMap());
  }

  Future<void> actualizarMascota(Mascota mascota) =>
      _mascotas.doc(mascota.id).update(mascota.toMap());

  Future<void> eliminarMascota(String id) => _mascotas.doc(id).delete();
}

// Datos e imágenes ficticios de demostración.
const mascotasDemo = [
  Mascota(
    id: 'demo-luna',
    experiencia: 'ninguna',
    nombre: 'Luna',
    especie: 'Perro',
    edad: 3,
    tamano: 'Mediano',
    rutaImagen: 'img/luna.png',
    descripcion: 'Ejemplo: mascota tranquila que necesita paseos diarios.',
    actividad: 'tranquila',
    espacio: 'pequeno',
    tiempoCuidados: 'moderado',
  ),
  Mascota(
    id: 'demo-milo',
    experiencia: 'basica',
    nombre: 'Milo',
    especie: 'Gato',
    edad: 2,
    tamano: 'Pequeno',
    rutaImagen: 'img/milo.png',
    descripcion: 'Ejemplo: gato activo que necesita juego diario.',
    actividad: 'activa',
    espacio: 'pequeno',
    tiempoCuidados: 'moderado',
  ),
  Mascota(
    id: 'demo-nala',
    experiencia: 'mucha',
    nombre: 'Nala',
    especie: 'Gato',
    edad: 6,
    tamano: 'Pequeño',
    rutaImagen: 'img/nala.jpg',
    descripcion: 'Ejemplo: disfruta de lugares tranquilos y compañía cercana. Su rutina requiere varias atenciones diarias y tiempo para sus cuidados.',
    actividad: 'tranquila',
    espacio: 'pequeno',
    tiempoCuidados: 'alto',
  ),
  Mascota(
    id: 'demo-kira',
    experiencia: 'basica',
    nombre: 'Kira',
    especie: 'Perro',
    edad: 1,
    tamano: 'Pequeño',
    rutaImagen: 'img/kira.jpg',
    descripcion: 'Ejemplo: curiosa y juguetona. Necesita paseos, juegos y sesiones cortas de aprendizaje varias veces al día, aunque su espacio de casa sea pequeño.',
    actividad: 'activa',
    espacio: 'pequeno',
    tiempoCuidados: 'alto',
  ),
  Mascota(
    id: 'demo-bruno',
    experiencia: 'ninguna',
    nombre: 'Bruno',
    especie: 'Perro',
    edad: 7,
    tamano: 'Grande',
    rutaImagen: 'img/bruno.jpg',
    descripcion: 'Ejemplo: de ritmo tranquilo, disfruta de paseos suaves y descansar cerca de su familia. Su ficha contempla espacio amplio y una rutina de cuidados moderada.',
    actividad: 'tranquila',
    espacio: 'amplio',
    tiempoCuidados: 'moderado',
  ),
  Mascota(
    id: 'demo-max',
    experiencia: 'basica',
    nombre: 'Max',
    especie: 'Perro',
    edad: 3,
    tamano: 'Mediano',
    rutaImagen: 'img/max.jpg',
    descripcion: 'Ejemplo: disfruta de paseos activos y juegos de buscar. Su rutina contempla un espacio amplio, actividad diaria y un tiempo de cuidados moderado.',
    actividad: 'activa',
    espacio: 'amplio',
    tiempoCuidados: 'moderado',
  ),
  Mascota(
    id: 'demo-coco',
    experiencia: 'mucha',
    nombre: 'Coco',
    especie: 'Gato',
    edad: 5,
    tamano: 'Mediano',
    rutaImagen: 'img/coco.jpg',
    descripcion: 'Ejemplo: tranquilo, disfruta de rincones de descanso en una casa amplia. Necesita cepillado frecuente y bastante tiempo de atención y compañía.',
    actividad: 'tranquila',
    espacio: 'amplio',
    tiempoCuidados: 'alto',
  ),
  Mascota(
    id: 'demo-rocky',
    experiencia: 'mucha',
    nombre: 'Rocky',
    especie: 'Perro',
    edad: 2,
    tamano: 'Grande',
    rutaImagen: 'img/rocky.jpg',
    descripcion: 'Ejemplo: enérgico, disfruta de recorridos largos y actividades de aprendizaje. Su ficha requiere espacio amplio y bastante tiempo diario para juegos, paseos y cuidados.',
    actividad: 'activa',
    espacio: 'amplio',
    tiempoCuidados: 'alto',
  ),
];
