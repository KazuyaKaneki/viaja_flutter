import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onLevelTap;
  final VoidCallback? onRankTap;
  final bool? isContributor;

  const ProfileHeaderWidget({
    super.key,
    required this.profile,
    this.onAvatarTap,
    this.onLevelTap,
    this.onRankTap,
    this.isContributor,
  });

  Widget _buildCoverImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (ctx, err, stack) => Container(
          color: AppColors.brandBlue,
        ),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (ctx, err, stack) => Container(
        color: AppColors.brandBlue,
      ),
    );
  }

  Widget _buildAvatarImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (ctx, err, stack) => const Icon(
          Icons.person,
          size: 60,
          color: AppColors.brandBlue,
        ),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (ctx, err, stack) => const Icon(
        Icons.person,
        size: 60,
        color: AppColors.brandBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showContributorBadge = isContributor ?? profile.isContributor;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              SizedBox(
                height: 140,
                width: double.infinity,
                child: _buildCoverImage(profile.coverPath),
              ),
              Positioned(
                top: 70,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite,
                        border: Border.all(
                          color: AppColors.brandBlue,
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowMedium,
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _buildAvatarImage(profile.avatarPath),
                      ),
                    ),
                    if (showContributorBadge)
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.rewardAmberDark,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.cardWhite,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowMedium,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            size: 20,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          profile.name,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '@${profile.username}',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.slateTextMuted,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Text(
            profile.bio,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.slateTextDark,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: InkWell(
            onTap: onLevelTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.brandBluePastel,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.brandBluePastel,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.explore,
                    size: 12,
                    color: AppColors.brandBlueDark,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Level ${profile.level}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandBlueDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
