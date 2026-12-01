import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:huellitas_match/core/widgets/mascota_image.dart';
import 'package:huellitas_match/models/mascota_model.dart';
import 'package:huellitas_match/repositories/mascota_repository.dart';

class MascotaFormScreen extends StatefulWidget {
  const MascotaFormScreen({super.key, required this.repositorio, this.mascota});

  final MascotaRepository repositorio;
  final Mascota? mascota;

  @override
  State<MascotaFormScreen> createState() => _MascotaFormScreenState();
}

class _MascotaFormScreenState extends State<MascotaFormScreen> {
  final _formulario = GlobalKey<FormState>();
  late String _nombre = widget.mascota?.nombre ?? '';
  late String _edad = widget.mascota?.edad.toString() ?? '';
  late String _descripcion = widget.mascota?.descripcion ?? '';
  late String _especie = widget.mascota?.especie ?? 'Perro';
  late String _tamano = widget.mascota?.tamano ?? 'Mediano';
  late String _actividad = widget.mascota?.actividad ?? 'tranquila';
  late String _espacio = widget.mascota?.espacio ?? 'pequeno';
  late String _cuidados = widget.mascota?.tiempoCuidados ?? 'moderado';
  late String _experiencia = widget.mascota?.experiencia ?? 'basica';
  bool _guardando = false;
  bool _seleccionandoFoto = false;
  Uint8List? _fotoNueva;
  String? _error;
  String? _errorFoto;

  Future<void> _seleccionarFoto() async {
    if (_seleccionandoFoto) return;
    setState(() {
      _seleccionandoFoto = true;
      _errorFoto = null;
    });
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 960,
        maxHeight: 960,
        imageQuality: 75,
        requestFullMetadata: false,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      if (bytes.length > 350 * 1024) {
        if (mounted) {
          setState(() => _errorFoto = 'Elige una foto más ligera.');
        }
        return;
      }
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 96);
      try {
        final cuadro = await codec.getNextFrame();
        cuadro.image.dispose();
      } finally {
        codec.dispose();
      }
      if (mounted) setState(() => _fotoNueva = bytes);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorFoto = 'No se pudo abrir la foto. Elige otra imagen.',
        );
      }
    } finally {
      if (mounted) setState(() => _seleccionandoFoto = false);
    }
  }

  Future<void> _guardar() async {
    final formulario = _formulario.currentState!;
    if (_guardando || _seleccionandoFoto || !formulario.validate()) return;
    formulario.save();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final mascota = Mascota(
      id: widget.mascota?.id ?? '',
      nombre: _nombre,
      edad: int.parse(_edad),
      descripcion: _descripcion,
      especie: _especie,
      tamano: _tamano,
      actividad: _actividad,
      espacio: _espacio,
      tiempoCuidados: _cuidados,
      experiencia: _experiencia,
      rutaImagen: widget.mascota?.rutaImagen ?? '',
      foto: _fotoNueva,
    );
    try {
      if (widget.mascota == null) {
        await widget.repositorio.crearMascota(mascota);
      } else {
        await widget.repositorio.actualizarMascota(mascota);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'No se pudo guardar la mascota. Revisa la conexión y tus permisos.';
        _guardando = false;
      });
    }
  }

  Widget _texto(
    String etiqueta,
    String inicial,
    ValueChanged<String> guardar, {
    bool esEdad = false,
    int lineas = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        enabled: !_guardando,
        initialValue: inicial,
        maxLines: lineas,
        keyboardType: esEdad ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: etiqueta),
        validator: (valor) {
          final texto = valor?.trim() ?? '';
          if (texto.isEmpty) return 'Completa este campo.';
          if (esEdad && (int.tryParse(texto) ?? -1) < 0) {
            return 'Escribe una edad en años completos, desde 0.';
          }
          return null;
        },
        onSaved: (valor) => guardar(valor!.trim()),
      ),
    );
  }

  Widget _opcion(
    String etiqueta,
    String inicial,
    Map<String, String> opciones,
    ValueChanged<String> guardar,
  ) {
    final valores = {
      if (!opciones.containsKey(inicial)) inicial: inicial,
      ...opciones,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: inicial,
        decoration: InputDecoration(labelText: etiqueta),
        items: [
          for (final opcion in valores.entries)
            DropdownMenuItem(value: opcion.key, child: Text(opcion.value)),
        ],
        onChanged: _guardando ? null : (valor) => guardar(valor!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_guardando,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mascota == null ? 'Nueva mascota' : 'Editar mascota',
        ),
      ),
      body: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_fotoNueva != null ||
                widget.mascota?.foto != null ||
                (widget.mascota?.rutaImagen.isNotEmpty ?? false))
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image(
                  image: imagenMascota(
                    widget.mascota?.rutaImagen ?? '',
                    _fotoNueva ?? widget.mascota?.foto,
                  ),
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.pets),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _guardando || _seleccionandoFoto
                  ? null
                  : _seleccionarFoto,
              icon: const Icon(Icons.photo_outlined),
              label: Text(
                _seleccionandoFoto ? 'Abriendo galería…' : 'Elegir foto',
              ),
            ),
            if (_errorFoto case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            _texto('Nombre', _nombre, (v) => _nombre = v),
            _texto('Edad en años', _edad, (v) => _edad = v, esEdad: true),
            _texto(
              'Descripción',
              _descripcion,
              (v) => _descripcion = v,
              lineas: 3,
            ),
            _opcion('Especie', _especie, const {
              'Perro': 'Perro',
              'Gato': 'Gato',
            }, (v) => _especie = v),
            _opcion('Tamaño', _tamano, const {
              'Pequeño': 'Pequeño',
              'Mediano': 'Mediano',
              'Grande': 'Grande',
            }, (v) => _tamano = v),
            _opcion('Actividad', _actividad, const {
              'tranquila': 'Tranquila',
              'activa': 'Activa',
            }, (v) => _actividad = v),
            _opcion('Espacio', _espacio, const {
              'pequeno': 'Pequeño',
              'mediano': 'Mediano',
              'amplio': 'Amplio',
            }, (v) => _espacio = v),
            _opcion('Tiempo de cuidados', _cuidados, const {
              'poco': 'Poco',
              'moderado': 'Moderado',
              'alto': 'Alto',
            }, (v) => _cuidados = v),
            _opcion('Experiencia', _experiencia, const {
              'ninguna': 'Ninguna',
              'basica': 'Básica',
              'mucha': 'Mucha',
            }, (v) => _experiencia = v),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(
              onPressed: _guardando || _seleccionandoFoto ? null : _guardar,
              child: Text(_guardando ? 'Guardando…' : 'Guardar mascota'),
            ),
          ],
        ),
      ),
    ),
  );
}
