import 'package:flutter/material.dart';
import 'package:huellitas_match/models/mascota_model.dart';

class CompararMascotasScreen extends StatefulWidget {
  final List<Mascota> mascotasFavoritas;

  const CompararMascotasScreen({
    super.key,
    required this.mascotasFavoritas,
  });

  @override
  State<CompararMascotasScreen> createState() => _CompararMascotasScreenState();
}

class _CompararMascotasScreenState extends State<CompararMascotasScreen> {
  Mascota? _mascotaA;
  Mascota? _mascotaB;

  @override
  void initState() {
    super.initState();
    if (widget.mascotasFavoritas.isNotEmpty) {
      _mascotaA = widget.mascotasFavoritas[0];
    }
    if (widget.mascotasFavoritas.length > 1) {
      _mascotaB = widget.mascotasFavoritas[1];
    }
  }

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

  String _formatearEdad(int edad) {
    return '$edad ${edad == 1 ? 'año' : 'años'}';
  }

  Future<void> _seleccionarMascota({required bool esLadoA}) async {
    final otraMascota = esLadoA ? _mascotaB : _mascotaA;
    final actual = esLadoA ? _mascotaA : _mascotaB;

    final elegida = await showModalBottomSheet<Mascota>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    const Icon(Icons.pets),
                    const SizedBox(width: 10),
                    Text(
                      esLadoA
                          ? 'Elegir primera mascota'
                          : 'Elegir segunda mascota',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.mascotasFavoritas.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final mascota = widget.mascotasFavoritas[index];
                    final yaEnOtroLado = mascota.id == otraMascota?.id;
                    final seleccionada = mascota.id == actual?.id;

                    return ListTile(
                      enabled: !yaEnOtroLado,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 52,
                          height: 52,
                          color: Colors.grey.shade100,
                          padding: const EdgeInsets.all(4),
                          child: _construirImagen(mascota.rutaImagen, alto: 44),
                        ),
                      ),
                      title: Text(
                        mascota.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        '${_formatearValor(mascota.especie)} • ${_formatearEdad(mascota.edad)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: seleccionada
                          ? Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : yaEnOtroLado
                              ? const Text(
                                  'En uso',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                )
                              : const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pop(context, mascota),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (elegida != null) {
      setState(() {
        if (esLadoA) {
          _mascotaA = elegida;
        } else {
          _mascotaB = elegida;
        }
      });
    }
  }

  Widget _construirImagen(String ruta, {double alto = 150}) {
    if (ruta.startsWith('http')) {
      return Image.network(
        ruta,
        height: alto,
        width: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.pets, size: 48, color: Colors.grey),
        ),
      );
    }
    return Image.asset(
      ruta,
      height: alto,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.pets, size: 48, color: Colors.grey),
      ),
    );
  }

  Widget _tarjetaMascota(Mascota mascota, {required bool esLadoA}) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _seleccionarMascota(esLadoA: esLadoA),
        child: Column(
          children: [
            Container(
              height: 160,
              width: double.infinity,
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              padding: const EdgeInsets.all(8),
              child: _construirImagen(mascota.rutaImagen, alto: 144),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(
                children: [
                  Text(
                    mascota.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatearValor(mascota.especie),
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _seleccionarMascota(esLadoA: esLadoA),
                    icon: const Icon(Icons.swap_horiz, size: 17),
                    label: const Text(
                      'Cambiar',
                      style: TextStyle(fontSize: 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaComparacion({
    required IconData icono,
    required String titulo,
    required String valorA,
    required String valorB,
    required bool sombreado,
    bool formatear = true,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textoA = formatear ? _formatearValor(valorA) : valorA;
    final textoB = formatear ? _formatearValor(valorB) : valorB;
    final coinciden = textoA.toLowerCase() == textoB.toLowerCase();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
      color: sombreado
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
          : Colors.transparent,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, size: 18, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                titulo,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  textoA,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: coinciden ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 26,
                color: colorScheme.outlineVariant,
              ),
              Expanded(
                child: Text(
                  textoB,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: coinciden ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.mascotasFavoritas.length < 2) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Comparar mascotas',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.compare_arrows_rounded,
                  size: 64,
                  color: colorScheme.primary.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Necesitas al menos 2 favoritos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Agrega dos o más mascotas a tus favoritos para poder compararlas aquí.',
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final a = _mascotaA!;
    final b = _mascotaB!;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Comparar mascotas',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _tarjetaMascota(a, esLadoA: true)),
                    const SizedBox(width: 14),
                    Expanded(child: _tarjetaMascota(b, esLadoA: false)),
                  ],
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: colorScheme.surface, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'VS',
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _filaComparacion(
                    icono: Icons.pets,
                    titulo: 'Especie',
                    valorA: a.especie,
                    valorB: b.especie,
                    sombreado: false,
                  ),
                  _filaComparacion(
                    icono: Icons.cake_outlined,
                    titulo: 'Edad',
                    valorA: _formatearEdad(a.edad),
                    valorB: _formatearEdad(b.edad),
                    sombreado: true,
                    formatear: false,
                  ),
                  _filaComparacion(
                    icono: Icons.straighten,
                    titulo: 'Tamaño',
                    valorA: a.tamano,
                    valorB: b.tamano,
                    sombreado: false,
                  ),
                  _filaComparacion(
                    icono: Icons.directions_run,
                    titulo: 'Actividad',
                    valorA: a.actividad,
                    valorB: b.actividad,
                    sombreado: true,
                  ),
                  _filaComparacion(
                    icono: Icons.schedule,
                    titulo: 'Cuidados',
                    valorA: a.tiempoCuidados,
                    valorB: b.tiempoCuidados,
                    sombreado: false,
                  ),
                  _filaComparacion(
                    icono: Icons.home_outlined,
                    titulo: 'Espacio ideal',
                    valorA: a.espacio,
                    valorB: b.espacio,
                    sombreado: true,
                  ),
                  _filaComparacion(
                    icono: Icons.star_outline,
                    titulo: 'Experiencia',
                    valorA: a.experiencia,
                    valorB: b.experiencia,
                    sombreado: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}