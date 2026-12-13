import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../extensions/context_extensions.dart';

/// Lets the user take a photo or choose one; returns null when cancelled.
Future<File?> pickPhoto(BuildContext context) async {
  final l10n = context.l10n;
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading:
                const Icon(Icons.photo_camera_outlined, color: Colors.black),
            title: Text(
              l10n.takePhoto,
              style: const TextStyle(color: Colors.black),
            ),
            onTap: () => Navigator.pop(sheet, ImageSource.camera),
          ),
          ListTile(
            leading:
                const Icon(Icons.photo_library_outlined, color: Colors.black),
            title: Text(
              l10n.chooseFromGallery,
              style: const TextStyle(color: Colors.black),
            ),
            onTap: () => Navigator.pop(sheet, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  // Re-encoding keeps the file well under the backend's 5 MB limit.
  final picked = await ImagePicker().pickImage(
    source: source,
    imageQuality: 85,
    maxWidth: 2000,
  );
  return picked == null ? null : File(picked.path);
}
