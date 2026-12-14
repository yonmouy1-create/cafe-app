import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double radius;
  final bool editable;

  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 30,
    this.editable = false,
  });

  @override
  Widget build(BuildContext context) {
    final initial = user.name.trim().isEmpty ? '?' : user.name.trim()[0].toUpperCase();
    final url = user.avatarUrl;

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      foregroundImage: (url == null || url.isEmpty) ? null : NetworkImage(url),
      child: Text(initial,
          style: AppText.headlineMd
              .copyWith(color: AppColors.onPrimary, fontSize: radius * 0.8)),
    );

    if (!editable) return avatar;

    return GestureDetector(
      onTap: () => showAvatarSheet(context),
      child: Stack(clipBehavior: Clip.none, children: [
        avatar,
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.surfaceLowest,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: const Icon(Icons.photo_camera, size: 16, color: AppColors.primary),
          ),
        ),
      ]),
    );
  }
}

Future<void> showAvatarSheet(BuildContext context) async {
  final hasPhoto = context.read<AuthProvider>().user?.avatarUrl != null;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Profile photo', style: AppText.titleLg),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(kIsWeb ? 'Choose a file' : 'Choose from gallery'),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _pickAndUpload(context, ImageSource.gallery);
            },
          ),
          if (!kIsWeb)
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickAndUpload(context, ImageSource.camera);
              },
            ),
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text('Remove photo',
                  style: AppText.bodyLg.copyWith(color: AppColors.error)),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _remove(context);
              },
            ),
        ]),
      ),
    ),
  );
}

Future<void> _pickAndUpload(BuildContext context, ImageSource source) async {
  final auth = context.read<AuthProvider>();
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    await auth.uploadAvatar(bytes, file.name.isEmpty ? 'avatar.jpg' : file.name);
    if (context.mounted) showMessage(context, 'Profile photo updated');
  } catch (e) {
    if (context.mounted) showMessage(context, errorText(e));
  }
}

Future<void> _remove(BuildContext context) async {
  try {
    await context.read<AuthProvider>().removeAvatar();
    if (context.mounted) showMessage(context, 'Profile photo removed');
  } catch (e) {
    if (context.mounted) showMessage(context, errorText(e));
  }
}