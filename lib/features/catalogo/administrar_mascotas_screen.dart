import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:huellitas_match/models/mascota_model.dart';
import 'package:huellitas_match/repositories/mascota_repository.dart';

import 'mascota_form_screen.dart';

class BotonAdministrarMascotas extends StatefulWidget {
  const BotonAdministrarMascotas({super.key, required this.repositorio});

  final MascotaRepository repositorio;

  @override
  State<BotonAdministrarMascotas> createState() =>
      _BotonAdministrarMascotasState();
}

class _BotonAdministrarMascotasState extends State<BotonAdministrarMascotas> {
  late final _esAdmin = FirebaseAuth.instance.idTokenChanges().asyncMap((
    usuario,
  ) async {
    final token = await usuario?.getIdTokenResult();
    return token?.claims?['admin'] == true;
  });

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: _esAdmin,
    builder: (context, permiso) {
      if (permiso.data != true) return const SizedBox.shrink();
      return IconButton(
        tooltip: 'Administrar mascotas',
        icon: const Icon(Icons.edit_note),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                AdministrarMascotasScreen(repositorio: widget.repositorio),
          ),
        ),
      );
    },
  );
}

class AdministrarMascotasScreen extends StatefulWidget {
  const AdministrarMascotasScreen({super.key, required this.repositorio});

  final MascotaRepository repositorio;

  @override
  State<AdministrarMascotasScreen> createState() =>
      _AdministrarMascotasScreenState();
}

class _AdministrarMascotasScreenState extends State<AdministrarMascotasScreen> {
  late var _mascotas = widget.repositorio.observarMascotas();
  bool _eliminando = false;

  Future<void> _abrirFormulario([Mascota? mascota]) async {
    final guardada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MascotaFormScreen(
          repositorio: widget.repositorio,
          mascota: mascota,
        ),
      ),
    );
    if (guardada == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Mascota guardada.')));
    }
  }

  Future<void> _eliminar(Mascota mascota) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar a ${mascota.nombre}?'),
        content: const Text('La ficha se quitará del catálogo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted || _eliminando) return;
    setState(() => _eliminando = true);
    String mensaje;
    try {
      await widget.repositorio.eliminarMascota(mascota.id);
      mensaje = 'Mascota eliminada.';
    } catch (_) {
      mensaje =
          'No se pudo eliminar la mascota. Revisa la conexión y tus permisos.';
    }
    if (!mounted) return;
    setState(() => _eliminando = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administrar mascotas')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _eliminando ? null : () => _abrirFormulario(),
      icon: const Icon(Icons.add),
      label: const Text('Nueva mascota'),
    ),
    body: StreamBuilder<List<Mascota>>(
      stream: _mascotas,
      builder: (context, resultado) {
        if (resultado.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(
                () => _mascotas = widget.repositorio.observarMascotas(),
              ),
              child: const Text('No se pudo cargar. Reintentar'),
            ),
          );
        }
        final mascotas = resultado.data;
        if (mascotas == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (mascotas.isEmpty) {
          return const Center(child: Text('Todavía no hay mascotas.'));
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          children: [
            if (_eliminando) const LinearProgressIndicator(),
            for (final mascota in mascotas)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.pets),
                  title: Text(mascota.nombre),
                  subtitle: Text(mascota.especie),
                  onTap: _eliminando ? null : () => _abrirFormulario(mascota),
                  trailing: IconButton(
                    tooltip: 'Eliminar ${mascota.nombre}',
                    onPressed: _eliminando ? null : () => _eliminar(mascota),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
