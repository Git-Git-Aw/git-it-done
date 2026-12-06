import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme.dart';
import 'avatar_art.dart';
import 'avatar_store.dart';

/// The round picture of a person: the photo or avatar they picked in My
/// profile, or their initials. [onDark] is for dark backgrounds (the side menu):
/// the initials are brown letters on gold, and the picture gets a thin light
/// ring. On a light background the initials are white on brown.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 36,
    this.onDark = false,
  });

  final AppUser user;
  final double size;
  final bool onDark;

  /// Two letters from a name ("Demo Landlord" gives "DL").
  static String initialsOf(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Widget _initials() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark ? lampAmber : brandDeep,
      ),
      child: Text(
        initialsOf(user.fullName),
        style: TextStyle(
          color: onDark ? brandDeep : Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AvatarStore.changes,
      builder: (context, value, child) {
        final choice = AvatarStore.of(user.id);
        Widget face;
        switch (choice.kind) {
          case AvatarKind.photo:
            face = ClipOval(
              child: Image.memory(
                choice.photo!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            );
          case AvatarKind.preset:
            face = PresetAvatar(id: choice.preset ?? 'f1', size: size);
          case AvatarKind.initials:
            return _initials();
        }
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: onDark
                ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5)
                : null,
          ),
          child: face,
        );
      },
    );
  }
}
