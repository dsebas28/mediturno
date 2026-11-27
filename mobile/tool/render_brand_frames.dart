// Herramienta de documentación (no forma parte de las pruebas): renderiza cuadro a cuadro las
// animaciones de la marca para los GIF del README.
//
//   flutter test tool/render_brand_frames.dart
//
// Deja los PNG en build/brand_frames/{logo,helix}/ a 30 cuadros por segundo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/theme/app_colors.dart';
import 'package:mediturno/shared/components/brand_logo.dart';
import 'package:mediturno/shared/components/dna_helix.dart';

const _frameMs = 33;

Future<void> _loadFonts() async {
  final loader = FontLoader('Poppins');
  for (final w in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Poppins-$w.ttf'));
  }
  await loader.load();
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey key,
  String dir,
  int frames,
) async {
  Directory(dir).createSync(recursive: true);
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: _frameMs));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/f${i.toString().padLeft(3, '0')}.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
  }
}

Future<void> _precacheEmblem(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.runAsync(
    () => precacheImage(
      const AssetImage(kBrandEmblem),
      tester.element(find.byType(SizedBox)),
    ),
  );
}

void main() {
  testWidgets('logo animado del splash', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(720, 620);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await _precacheEmblem(tester);

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: const Material(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.1,
                  colors: [AppColors.white, Color(0xFFE9F3FC)],
                ),
              ),
              child: Center(
                child: AnimatedBrandLogo(
                  size: 120,
                  tagline: 'Tu salud, a tiempo',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // 2 s de animación + 1 s quieto al final para que se lea el lema.
    await _capture(tester, key, 'build/brand_frames/logo', 90);
  });

  testWidgets('hélice de ADN del login', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(1200, 640);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    const style = TextStyle(
      fontFamily: 'Poppins',
      fontSize: 46,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: AppColors.white,
    );
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: Material(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.authBackgroundTop,
                    AppColors.authBackground,
                  ],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tu salud,', style: style),
                          ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback:
                                AppColors.vitalGradient.createShader,
                            child: const Text('a tiempo.', style: style),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 280, child: DnaHelix(rungs: 16)),
                  const SizedBox(width: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Una vuelta completa de la hélice (7 s) para que el GIF se repita sin saltos.
    await _capture(tester, key, 'build/brand_frames/helix', 212);
  });
}
