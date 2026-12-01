import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_result.dart';
import '../../../core/providers.dart';
import '../../../core/text/initials.dart';
import '../../../core/theme/tokens.dart';
import '../data/profile_models.dart';
import '../profile_providers.dart';

/// Page 40's `.avatar` — 65px, 18px radius, a 3px ring — now a real
/// photograph (client, 27-11-2026: *"real time for profile photo"*).
///
/// The column and the two routes landed on the API the same day, so this is
/// the first screen in the app that can show one. **Initials remain the
/// fallback**, not a placeholder image: they were drawn here from 24-11-2026
/// precisely because there was no photo, and most accounts still have none.
///
/// Tapping it offers Gallery, Camera and — once there is a photo — Remove.
/// The picked file goes straight up; there is no crop step, because a crop
/// UI is a screen and no design supplies one. The response is the whole
/// profile, so `customerProfileProvider` is refreshed from the write rather
/// than re-read afterwards.
class ProfilePhoto extends ConsumerStatefulWidget {
  const ProfilePhoto({super.key, required this.profile});

  final CustomerProfile profile;

  @override
  ConsumerState<ProfilePhoto> createState() => _State();
}

class _State extends ConsumerState<ProfilePhoto> {
  bool _busy = false;

  Future<void> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      // Sent as picked, but asking the plugin for something sane keeps a 12 MP
      // camera file under the API's 5 MB limit without a crop screen.
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (picked == null) return;

    await _run(
      () => ref.read(profileRepositoryProvider).uploadPhoto(picked.path),
      done: 'Photo updated',
    );
  }

  Future<void> _remove() => _run(
    () => ref.read(profileRepositoryProvider).removePhoto(),
    done: 'Photo removed',
  );

  Future<void> _run(
    Future<ApiResult<CustomerProfile>> Function() write, {
    required String done,
  }) async {
    setState(() => _busy = true);
    final result = await write();
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess(:final data):
        // The write answered with the new profile, so the screen is updated
        // from it instead of asking the API again for what it was just told.
        ref.read(customerProfileProvider.notifier).set(data);
        _say(done);
      case ApiFailure(:final message):
        _say(message);
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _offerChoices() async {
    final hasPhoto = widget.profile.photoUrl?.isNotEmpty == true;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: HFColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetRow(
              icon: Icons.photo_library_outlined,
              label: 'Choose from gallery',
              onTap: () => Navigator.of(sheet).pop('gallery'),
            ),
            _SheetRow(
              icon: Icons.photo_camera_outlined,
              label: 'Take a photo',
              onTap: () => Navigator.of(sheet).pop('camera'),
            ),
            if (hasPhoto)
              _SheetRow(
                icon: Icons.delete_outline,
                label: 'Remove photo',
                destructive: true,
                onTap: () => Navigator.of(sheet).pop('remove'),
              ),
          ],
        ),
      ),
    );

    switch (choice) {
      case 'gallery':
        await _pick(ImageSource.gallery);
      case 'camera':
        await _pick(ImageSource.camera);
      case 'remove':
        await _remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.profile.photoUrl;
    final initials = hfInitials(widget.profile.name);

    return Semantics(
      button: true,
      label: url == null || url.isEmpty
          ? 'Add a profile photo'
          : 'Change your profile photo',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _busy ? null : _offerChoices,
        child: Stack(
          children: [
            Container(
              height: 65,
              width: 65,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: HFColors.iconWash,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: HFColors.panelSoft, width: 3),
              ),
              child: url == null || url.isEmpty
                  ? _Initials(initials: initials)
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      height: 65,
                      width: 65,
                      // A photo that will not load falls back to the initials
                      // rather than to a broken-image glyph.
                      errorBuilder: (_, _, _) => _Initials(initials: initials),
                    ),
            ),
            if (_busy)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: HFColors.ink.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              )
            else
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  height: 21,
                  width: 21,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: HFColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: HFColors.searchFill, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    if (initials.isEmpty) {
      return const Icon(
        Icons.person_outline,
        size: 28,
        color: HFColors.primary,
      );
    }

    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: HFColors.primary,
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final ink = destructive ? HFColors.logoutInk : HFColors.ink;

    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 19, color: ink),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: HFFonts.body,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
  }
}
