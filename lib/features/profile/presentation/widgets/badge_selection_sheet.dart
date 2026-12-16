import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';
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
    return showViajaAdaptivePicker<void>(
      context: context,
      maxDialogWidth: 480,
      backgroundColor: context.cardBg,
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
  final TextEditingController _searchController = TextEditingController();
  late List<String> _selectedIds;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedIds = List<String>.from(widget.initialSelectedIds);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final q = _searchQuery.trim().toLowerCase();
    final filteredBadges = q.isEmpty
        ? unlockedBadges
        : unlockedBadges
              .where(
                (b) =>
                    b.name.toLowerCase().contains(q) ||
                    b.description.toLowerCase().contains(q) ||
                    b.category.name.toLowerCase().contains(q),
              )
              .toList();
    final isPopup = ResponsiveLayout.isTabletOrDesktop(context);

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            isPopup ? 18 : 14,
            18,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isPopup) ...[
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilih Lencana Terpilih',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_selectedIds.length}/4 Terpilih',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih maksimal 4 lencana yang sudah kamu raih untuk ditampilkan di profil publik.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: context.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              if (unlockedBadges.isNotEmpty) ...[
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.poppins(fontSize: 13, color: context.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Cari lencana…',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: context.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: context.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    filled: true,
                    fillColor: context.subtleBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Flexible(
                child: filteredBadges.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            unlockedBadges.isEmpty
                                ? 'Belum ada lencana yang diraih.'
                                : 'Lencana tidak ditemukan.',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredBadges.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final badge = filteredBadges[index];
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
                                    ? (context.isDarkMode
                                          ? context.brandColor.withValues(alpha: 0.16)
                                          : AppColors.brandBluePastel.withValues(
                                              alpha: 0.3,
                                            ))
                                    : context.subtleBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? context.brandColor
                                      : context.borderColor,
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
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          badge.location,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: context.textSecondary,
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
                                        ? context.brandColor
                                        : context.dividerColor,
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
