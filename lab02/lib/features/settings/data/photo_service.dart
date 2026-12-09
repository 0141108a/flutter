import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_outcome.dart';
import 'photo_result.dart';

class PhotoService {
  Future<PhotoResult> takeProfilePhoto({String? replacing}) async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      return const PhotoResult(PhotoOutcome.permanentlyDenied);
    }
    if (!status.isGranted) {
      return const PhotoResult(PhotoOutcome.denied);
    }

    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
      );
    } on PlatformException {
      return const PhotoResult(PhotoOutcome.denied);
    }
    if (picked == null) {
      return const PhotoResult(PhotoOutcome.cancelled);
    }

    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = File('${dir.path}/profile_$stamp.jpg');
    await File(picked.path).copy(target.path);
    if (replacing != null) {
      final old = File(replacing);
      if (old.existsSync()) {
        await old.delete();
      }
    }
    return PhotoResult(PhotoOutcome.saved, target.path);
  }
}
