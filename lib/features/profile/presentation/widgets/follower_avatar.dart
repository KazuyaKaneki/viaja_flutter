import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class FollowerAvatar extends StatelessWidget {
  final FollowerUser user;
  final double size;

  const FollowerAvatar({super.key, required this.user, required this.size});

  Widget _initialsAvatar() {
    return Container(
      key: ValueKey('follower-initials-${user.id}'),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.missionPurplePastel,
        shape: BoxShape.circle,
      ),
      child: Text(
        user.initials,
        style: GoogleFonts.poppins(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: AppColors.missionPurple,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!user.hasAvatar) return _initialsAvatar();
    return ClipOval(
      child: AppPathImage(
        path: user.avatarPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        fallback: _initialsAvatar(),
      ),
    );
  }
}
