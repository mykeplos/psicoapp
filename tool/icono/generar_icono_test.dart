// Genera las imágenes del ícono de la app (assets/icon/*.png) dibujando la
// letra griega ψ (psi) con código.
//
// Uso (desde la raíz del proyecto):
//   flutter test tool/icono/generar_icono_test.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _blue = Color(0xFF0B6FB0);
const _blueLight = Color(0xFF2A93D5);
const _size = 1024.0;

/// Dibuja ψ en un lienzo de 1024 × 1024. [scale] achica la letra hacia el
/// centro (para el ícono adaptable, que recorta los bordes).
void _paintPsi(Canvas canvas, {double scale = 1, Color color = const Color(0xFFFFFFFF)}) {
  canvas
    ..save()
    ..translate(_size / 2, _size / 2)
    ..scale(scale)
    ..translate(-_size / 2, -_size / 2);
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 84
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  // Copa de la ψ: dos brazos que bajan y se unen en un arco.
  final cup = Path()
    ..moveTo(300, 300)
    ..lineTo(300, 430)
    ..arcToPoint(
      const Offset(724, 430),
      radius: const Radius.circular(212),
      clockwise: false,
    )
    ..lineTo(724, 300);
  canvas
    ..drawPath(cup, paint)
    // Tallo central.
    ..drawLine(const Offset(512, 230), const Offset(512, 800), paint)
    // Base.
    ..drawLine(const Offset(420, 800), const Offset(604, 800), paint)
    ..restore();
}

Future<void> _save(String path, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    _size.toInt(),
    _size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

void main() {
  test('genera las imágenes del ícono', () async {
    const rect = Rect.fromLTWH(0, 0, _size, _size);
    final gradient = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_blueLight, _blue],
      ).createShader(rect);

    // Ícono clásico: fondo azul completo con la ψ.
    await _save('assets/icon/icono.png', (canvas) {
      canvas.drawRect(rect, gradient);
      _paintPsi(canvas, scale: 0.78);
    });

    // Ícono adaptable de Android: solo la ψ (flutter_launcher_icons agrega
    // un margen de 16 % y el sistema recorta un círculo, gota o cuadrado).
    await _save('assets/icon/icono_frente.png', (canvas) {
      _paintPsi(canvas, scale: 1.15);
    });

    // Pantalla de carga: ψ azul sobre fondo claro (y blanca en modo oscuro).
    await _save('assets/icon/carga.png', (canvas) {
      _paintPsi(canvas, scale: 0.6, color: _blue);
    });
    await _save('assets/icon/carga_oscuro.png', (canvas) {
      _paintPsi(canvas, scale: 0.6, color: const Color(0xFF5BB8F0));
    });

    for (final name in ['icono', 'icono_frente', 'carga', 'carga_oscuro']) {
      expect(File('assets/icon/$name.png').existsSync(), isTrue);
    }
  });
}
