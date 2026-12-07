import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class BadgeSelectionSheet extends StatefulWidget {
  final List<ProfileBadge> allBadges;
  final List<String> initialSelectedIds;
  final ValueChanged<List<String>> onSave;

  const BadgeSelectionSheet({
    super.key,
    required this.allBadges,
    required this.initialSelectedIds,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ProfileBadge> allBadges,
    required List<String> currentSelectedIds,
    required ValueChanged<List<String>> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => BadgeSelectionSheet(
        allBadges: allBadges,
        initialSelectedIds: currentSelectedIds,
        onSave: onSave,
      ),
    );
  }

  @override
  State<BadgeSelectionSheet> createState() => _BadgeSelectionSheetState();
}

class _BadgeSelectionSheetState extends State<BadgeSelectionSheet> {
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List<String>.from(widget.initialSelectedIds);
  }

  void _toggleBadge(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        if (_selectedIds.length >= 4) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Maksimal 4 lencana terpilih',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              backgroundColor: AppColors.navyDarkText,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          _selectedIds.add(id);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unlockedBadges = widget.allBadges.where((b) => b.isUnlocked).toList();

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Pilih Lencana Terpilih',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_selectedIds.length}/4 Terpilih',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlueDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.slateTextMuted,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => AppNav.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih maksimal 4 lencana yang sudah kamu raih untuk ditampilkan di profil publik.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: unlockedBadges.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Belum ada lencana yang diraih.',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: unlockedBadges.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final badge = unlockedBadges[index];
                          final isSelected = _selectedIds.contains(badge.id);

                          return InkWell(
                            onTap: () => _toggleBadge(badge.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandBluePastel.withValues(
                                        alpha: 0.3,
                                      )
                                    : AppColors.pageBackgroundAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandBlue
                                      : AppColors.slateBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: _getBadgeGradient(badge),
                                    ),
                                    child: Icon(
                                      _getBadgeIcon(badge.iconKey),
                                      size: 18,
                                      color: AppColors.cardWhite,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${badge.name} • ${badge.subtitle}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.navyDarkText,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          badge.location,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: AppColors.slateTextMuted,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: isSelected
                                        ? AppColors.brandBlue
                                        : AppColors.slateDivider,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: unlockedBadges.isEmpty
                      ? null
                      : () {
                          widget.onSave(_selectedIds);
                          AppNav.pop(context);
                        },
                  child: Text(
                    'Simpan Lencana Terpilih',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getBadgeGradient(ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeGradient(
      badge.iconKey,
      category: badge.category,
      isUnlocked: badge.isUnlocked,
    );
  }

  IconData _getBadgeIcon(String key) {
    return BadgeVisualHelper.getBadgeIcon(key);
  }
}
