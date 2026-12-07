import 'package:flutter/material.dart';
import 'package:huellitas_match/features/catalogo/administrar_mascotas_screen.dart';
import 'package:provider/provider.dart';

import 'package:huellitas_match/features/catalogo/mascota_catalog_screen.dart';
import 'package:huellitas_match/repositories/mascota_repository.dart';
import 'package:huellitas_match/features/encuesta/encuesta_provider.dart';
import 'package:huellitas_match/features/encuesta/encuesta_screen.dart';
import 'package:huellitas_match/features/favoritos/favoritos_screen.dart';
import 'package:huellitas_match/features/favoritos/boton_favorito.dart';
import 'package:huellitas_match/features/sugerencias/sugerencias_service.dart';
import 'package:huellitas_match/models/mascota_model.dart';
import 'package:huellitas_match/features/auth/auth_provider.dart';

class CatalogoIntegradoScreen extends StatefulWidget {
  const CatalogoIntegradoScreen({
    super.key,
    this.repositorio = const MascotaRepository(),
  });

  final MascotaRepository repositorio;

  @override
  State<CatalogoIntegradoScreen> createState() =>
      _CatalogoIntegradoScreenState();
}

class _CatalogoIntegradoScreenState extends State<CatalogoIntegradoScreen> {
  late Stream<List<Mascota>> _mascotas = widget.repositorio.observarMascotas();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Mascota>>(
      stream: _mascotas,
      initialData: widget.repositorio.firestore == null
          ? widget.repositorio.obtenerMascotas()
          : null,
      builder: (context, resultado) {
        if (resultado.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Catálogo')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No pudimos cargar las mascotas.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _mascotas = widget.repositorio.observarMascotas();
                    }),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }
        final mascotas = resultado.data;
        if (mascotas == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Catálogo')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return _construirCatalogo(context, mascotas);
      },
    );
  }

  Widget _construirCatalogo(BuildContext context, List<Mascota> mascotas) {
    final encuesta = context.watch<EncuestaProvider>();
    final auth = context.watch<AuthProvider>();

    final ordenadas = SugerenciasService.ordenarSugerencias(
      mascotas: mascotas,
      espacioUsuario: encuesta.espacio,
      tiempoUsuario: encuesta.tiempoCuidados,
      actividadUsuario: encuesta.actividad,
      getEspacio: (m) => m.espacio,
      getTiempo: (m) => m.tiempoCuidados,
      getActividad: (m) => m.actividad,
      experienciaUsuario: encuesta.experiencia,
      tamanoUsuario: encuesta.tamanoPreferido,
      getExperiencia: (m) => m.experiencia,
      getTamano: (m) => m.tamano,
    );
    final motivos = SugerenciasService.obtenerMotivos(
      mascotas: ordenadas,
      espacio: encuesta.espacio,
      tiempo: encuesta.tiempoCuidados,
      actividad: encuesta.actividad,
      experiencia: encuesta.experiencia,
      tamano: encuesta.tamanoPreferido,
    );
    return MascotaCatalogScreen(
      accionAdministrar: (widget.repositorio.firestore != null && auth.esAdmin)
          ? BotonAdministrarMascotas(repositorio: widget.repositorio)
          : null,
      mascotasOrdenadas: ordenadas,
      sugerencias: motivos,
      construirFavorito: (m) => BotonFavorito(mascota: m),
      construirCorazon: (m) => BotonFavorito(mascota: m, compacto: true),
      abrirEncuesta: () async {
        final encuestaProv = context.read<EncuestaProvider>();
        final authProv = context.read<AuthProvider>();
        if (!encuestaProv.encuestaCompleta && authProv.estaAutenticado) {
          if (authProv.respuestasEncuesta == null) {
            await authProv.cargarPerfilActual();
          }
          encuestaProv.cargarDesdeMapa(authProv.respuestasEncuesta);
        }
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const EncuestaScreen(volverAlCatalogo: true),
          ),
        );
      },
      abrirFavoritos: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => FavoritosScreen(todasLasMascotas: mascotas),
        ),
      ),
    );
  }
}
