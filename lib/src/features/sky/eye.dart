import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final eyeProvider = Provider((_) => openEye);

Future<CameraController?> openEye() async {
  CameraController? eye;
  try {
    final back = (await availableCameras())
        .where((camera) => camera.lensDirection == CameraLensDirection.back)
        .firstOrNull;
    if (back == null) return null;
    eye = CameraController(back, ResolutionPreset.high, enableAudio: false);
    await eye.initialize();
    await eye.lockCaptureOrientation(DeviceOrientation.portraitUp);
    return eye;
  } on Object {
    await eye?.dispose();
    return null;
  }
}

class EyeView extends StatelessWidget {
  const EyeView(this.eye, {super.key});

  final CameraController eye;

  @override
  Widget build(BuildContext context) {
    final size = eye.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.shortestSide,
          height: size.longestSide,
          child: CameraPreview(eye),
        ),
      ),
    );
  }
}
