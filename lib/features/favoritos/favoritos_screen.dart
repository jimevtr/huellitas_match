import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:huellitas_match/models/mascota_model.dart';
import 'package:huellitas_match/repositories/mascota_repository.dart';
import 'favoritos_provider.dart';
import 'comparar_mascotas_screen.dart';

class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  String _formatearValor(String valor) {
    final limpio = valor.trim();
    if (limpio.isEmpty) return limpio;

    const reemplazos = {
      'pequeno': 'Pequeño',
      'pequena': 'Pequeña',
      'jardin': 'Jardín',
      'casa con jardin': 'Casa con jardín',
      'basico': 'Básico',
      'basica': 'Básica',
      'minimo': 'Mínimo',
      'minima': 'Mínima',
      'maximo': 'Máximo',
      'rapido': 'Rápido',
      'facil': 'Fácil',
      'dificil': 'Difícil',
      'energia': 'Energía',
      'tambien': 'También',
    };

    final clave = limpio.toLowerCase();
    if (reemplazos.containsKey(clave)) {
      return reemplazos[clave]!;
    }

    final resultado = limpio
        .replaceAll('pequeno', 'pequeño')
        .replaceAll('Pequeno', 'Pequeño')
        .replaceAll('pequena', 'pequeña')
        .replaceAll('Pequena', 'Pequeña')
        .replaceAll('jardin', 'jardín')
        .replaceAll('Jardin', 'Jardín')
        .replaceAll('basico', 'básico')
        .replaceAll('Basico', 'Básico')
        .replaceAll('basica', 'básica')
        .replaceAll('Basica', 'Básica');

    return resultado[0].toUpperCase() + resultado.substring(1);
  }

  Widget _imagenMascota(BuildContext context, String ruta) {
    final colorScheme = Theme.of(context).colorScheme;

    final imagen = ruta.startsWith('http')
        ? Image.network(
            ruta,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.pets,
              size: 40,
              color: colorScheme.primary.withValues(alpha: 0.6),
            ),
          )
        : Image.asset(
            ruta,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.pets,
              size: 40,
              color: colorScheme.primary.withValues(alpha: 0.6),
            ),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 92,
        height: 92,
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        padding: const EdgeInsets.all(6),
        child: imagen,
      ),
    );
  }

  Widget _etiquetaDato(
    BuildContext context, {
    required IconData icono,
    required String texto,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            texto,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaFavorito(
    BuildContext context, {
    required Mascota mascota,
    required FavoritosProvider favoritosProvider,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _imagenMascota(context, mascota.rutaImagen),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          mascota.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.red.withValues(alpha: 0.1),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Quitar de favoritos',
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 24,
                          ),
                          onPressed: () {
                            favoritosProvider.toggleFavorito(mascota.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${mascota.nombre} se quitó de favoritos',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  action: SnackBarAction(
                                    label: 'Deshacer',
                                    onPressed: () {
                                      favoritosProvider
                                          .agregarFavorito(mascota.id);
                                    },
                                  ),
                                ),
                              );
                          },
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_formatearValor(mascota.especie)} • ${mascota.edad} ${mascota.edad == 1 ? 'año' : 'años'}',
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _etiquetaDato(
                        context,
                        icono: Icons.straighten,
                        texto: _formatearValor(mascota.tamano),
                      ),
                      _etiquetaDato(
                        context,
                        icono: Icons.directions_run,
                        texto: _formatearValor(mascota.actividad),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Aún no tienes favoritos',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Toca el corazón en las mascotas del catálogo para guardarlas aquí y compararlas.',
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritosProvider = context.watch<FavoritosProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final todasLasMascotas = MascotaRepository().obtenerMascotas();
    final mascotasFavoritas = todasLasMascotas
        .where((m) => favoritosProvider.esFavorito(m.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mis Favoritos',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: favoritosProvider.cargando
          ? const Center(child: CircularProgressIndicator())
          : mascotasFavoritas.isEmpty
              ? _estadoVacio(context)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${mascotasFavoritas.length} ${mascotasFavoritas.length == 1 ? 'mascota guardada' : 'mascotas guardadas'}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (mascotasFavoritas.length == 1)
                            Text(
                              'Agrega 1 más para comparar',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    ...mascotasFavoritas.map(
                      (mascota) => _tarjetaFavorito(
                        context,
                        mascota: mascota,
                        favoritosProvider: favoritosProvider,
                      ),
                    ),
                  ],
                ),
      floatingActionButton: mascotasFavoritas.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                if (mascotasFavoritas.length < 2) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Agrega al menos 2 mascotas a favoritos para comparar.',
                          style: TextStyle(fontSize: 15),
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CompararMascotasScreen(
                      mascotasFavoritas: mascotasFavoritas,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.compare_arrows_rounded, size: 24),
              label: const Text(
                'Comparar mascotas',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }
}