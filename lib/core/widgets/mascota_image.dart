import 'dart:typed_data';

import 'package:flutter/material.dart';

ImageProvider imagenMascota(String ruta, Uint8List? foto) {
  if (foto != null) return MemoryImage(foto);
  return AssetImage(ruta);
}
