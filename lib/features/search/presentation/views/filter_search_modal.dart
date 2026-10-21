import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

Future<void> showSearchFilterModal(BuildContext context, WidgetRef ref) async {
  ref.read(searchViewModelProvider.notifier).beginFilter();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.slateTextDark.withValues(alpha: 0.56),
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.8,
      alignment: Alignment.bottomCenter,
      child: Material(
        color: AppColors.cardWhite,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SafeArea(
          top: false,
          child: Consumer(
            builder: (context, ref, child) {
              final state = ref.watch(searchViewModelProvider);
              final viewModel = ref.read(searchViewModelProvider.notifier);
              final filters = state.filterDraft;
              if (filters == null) return const SizedBox.shrink();
              return Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.slateBorderLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Material(
                          color: AppColors.pageBackground,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: const SizedBox(
                              width: 30,
                              height: 30,
                              child: Icon(
                                Icons.close_rounded,
                                color: AppColors.slateTextMuted,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Filter',
                          style: GoogleFonts.poppins(
                            color: AppColors.slateTextDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: viewModel.resetFilterDraft,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.brandBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: const Size(42, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Reset',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const _FilterSectionTitle('Jarak Maksimal'),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBluePastel,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  filters.distanceLabel,
                                  style: GoogleFonts.poppins(
                                    color: AppColors.brandBlueDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 6,
                              activeTrackColor: AppColors.slateBorder,
                              inactiveTrackColor: AppColors.slateBorder,
                              thumbColor: AppColors.brandBlue,
                              overlayColor: AppColors.transparent,
                              overlayShape: SliderComponentShape.noOverlay,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 5,
                                elevation: 0,
                              ),
                              trackShape: const RoundedRectSliderTrackShape(),
                            ),
                            child: Slider(
                              value: filters.maxDistanceKm.clamp(
                                0,
                                SearchFilters.distanceLimitMaxKm,
                              ),
                              min: 0,
                              max: SearchFilters.distanceLimitMaxKm,
                              divisions: (SearchFilters.distanceLimitMaxKm /
                                      SearchFilters.distanceStepKm)
                                  .round(),
                              onChanged: viewModel.setFilterDistance,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const _ScaleLabel('0 km'),
                                const _ScaleLabel('750 km'),
                                const _ScaleLabel('1.500 km'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 27),
                          const _FilterSectionTitle('Rating Petualang'),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: [
                              _RatingOption(
                                label: 'Semua',
                                value: 0,
                                selected: filters.minimumRating == 0,
                                onTap: viewModel.setFilterRating,
                              ),
                              _RatingOption(
                                label: '4,0+',
                                value: 4,
                                selected: filters.minimumRating == 4,
                                onTap: viewModel.setFilterRating,
                              ),
                              _RatingOption(
                                label: '4,5+',
                                value: 4.5,
                                selected: filters.minimumRating == 4.5,
                                onTap: viewModel.setFilterRating,
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              const _FilterSectionTitle('Tingkat Kesulitan'),
                              const Spacer(),
                              Text(
                                'Eksplorasi',
                                style: GoogleFonts.poppins(
                                  color: AppColors.slateTextMuted,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Expanded(
                                child: _DifficultyOption(
                                  label: 'Santai',
                                  value: 'Santai',
                                  selected: filters.difficulty == 'Santai',
                                  background: AppColors.successGreenPastel,
                                  foreground: AppColors.successGreenText,
                                  onTap: viewModel.setFilterDifficulty,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: _DifficultyOption(
                                label: 'Sedang',
                                value: 'Sedang',
                                selected: filters.difficulty == 'Sedang',
                                background: AppColors.brandBluePastel,
                                foreground: AppColors.brandBlueDark,
                                  onTap: viewModel.setFilterDifficulty,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: _DifficultyOption(
                                  label: 'Sulit',
                                  value: 'Sulit',
                                  selected: filters.difficulty == 'Sulit',
                                  background: AppColors.socialPinkPastel,
                                  foreground: AppColors.socialPinkText,
                                  onTap: viewModel.setFilterDifficulty,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          const _FilterSectionTitle('Harga Tiket Masuk'),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 7,
                            runSpacing: 8,
                            children: [
                              _PriceOption(
                                label: 'Gratis',
                                value: TicketPriceBand.free,
                                selected: filters.ticketPriceBand ==
                                    TicketPriceBand.free,
                                background: AppColors.successGreenPastel,
                                foreground: AppColors.successGreenText,
                                onTap: viewModel.setFilterTicketPrice,
                              ),
                              _PriceOption(
                                label: '< Rp 25.000',
                                value: TicketPriceBand.under25k,
                                selected: filters.ticketPriceBand ==
                                    TicketPriceBand.under25k,
                                background: AppColors.brandBluePastel,
                                foreground: AppColors.brandBlueDark,
                                onTap: viewModel.setFilterTicketPrice,
                              ),
                              _PriceOption(
                                label: 'Rp 25k – 50k',
                                value: TicketPriceBand.between25kAnd50k,
                                selected: filters.ticketPriceBand ==
                                    TicketPriceBand.between25kAnd50k,
                                background: AppColors.infoCyanPastel,
                                foreground: AppColors.infoCyanText,
                                onTap: viewModel.setFilterTicketPrice,
                              ),
                              _PriceOption(
                                label: '> Rp 50.000',
                                value: TicketPriceBand.over50k,
                                selected: filters.ticketPriceBand ==
                                    TicketPriceBand.over50k,
                                background: AppColors.missionPurplePastel,
                                foreground: AppColors.missionPurpleText,
                                onTap: viewModel.setFilterTicketPrice,
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          const _FilterSectionTitle('Kategori Petualangan'),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 9,
                            runSpacing: 8,
                            children: [
                              _AdventureOption(
                                label: 'Gunung & Alam',
                                value: 'Gunung & Alam',
                                selected:
                                    filters.adventureCategory == 'Gunung & Alam',
                                icon: Icons.landscape_outlined,
                                background: AppColors.successGreenPastel,
                                selectedBackground: AppColors.successGreen,
                                foreground: AppColors.successGreenText,
                                onTap: viewModel.setFilterAdventureCategory,
                              ),
                              _AdventureOption(
                                label: 'Wisata Budaya',
                                value: 'Wisata Budaya',
                                selected:
                                    filters.adventureCategory == 'Wisata Budaya',
                                icon: Icons.account_balance_outlined,
                                background: AppColors.rewardAmberPastel,
                                selectedBackground: AppColors.rewardAmber,
                                foreground: AppColors.rewardAmberText,
                                onTap: viewModel.setFilterAdventureCategory,
                              ),
                              _AdventureOption(
                                label: 'Bahari & Pantai',
                                value: 'Bahari & Pantai',
                                selected: filters.adventureCategory ==
                                    'Bahari & Pantai',
                                icon: Icons.waves_rounded,
                                background: AppColors.infoCyanPastel,
                                selectedBackground: AppColors.infoCyanDark,
                                foreground: AppColors.infoCyanText,
                                onTap: viewModel.setFilterAdventureCategory,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                    decoration: const BoxDecoration(
                      color: AppColors.cardWhite,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 10,
                          offset: Offset(0, -3),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton.icon(
                        onPressed: () {
                          viewModel.applyFilterDraft();
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          'Tampilkan ${viewModel.filterPreviewDestinations.length} Destinasi',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandBlue,
                          foregroundColor: AppColors.cardWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _FilterSectionTitle extends StatelessWidget {
  final String label;

  const _FilterSectionTitle(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        color: AppColors.slateTextDark,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ScaleLabel extends StatelessWidget {
  final String label;

  const _ScaleLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        color: AppColors.slateTextMuted,
        fontSize: 9,
      ),
    );
  }
}

class _RatingOption extends StatelessWidget {
  final String label;
  final double value;
  final bool selected;
  final ValueChanged<double> onTap;

  const _RatingOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRating = value > 0;
    return _OptionChip(
      label: label,
      icon: value == 0 ? null : Icons.star_rounded,
      selected: selected,
      background: selected
          ? (isRating ? AppColors.rewardAmber : AppColors.brandBlue)
          : (isRating ? AppColors.rewardAmberPastel : AppColors.pageBackground),
      foreground: selected
          ? AppColors.cardWhite
          : (isRating ? AppColors.rewardAmberText : AppColors.slateTextMedium),
      onTap: () => onTap(value),
    );
  }
}

class _DifficultyOption extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final Color background;
  final Color foreground;
  final ValueChanged<String?> onTap;

  const _DifficultyOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionChip(
      label: label,
      selected: selected,
      background: selected ? AppColors.brandBlue : background,
      foreground: selected ? AppColors.cardWhite : foreground,
      fullWidth: true,
      onTap: () => onTap(selected ? null : value),
    );
  }
}

class _PriceOption extends StatelessWidget {
  final String label;
  final TicketPriceBand value;
  final bool selected;
  final Color background;
  final Color foreground;
  final ValueChanged<TicketPriceBand?> onTap;

  const _PriceOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionChip(
      label: label,
      selected: selected,
      background: selected ? AppColors.brandBlue : background,
      foreground: selected ? AppColors.cardWhite : foreground,
      onTap: () => onTap(selected ? null : value),
    );
  }
}

class _AdventureOption extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final IconData icon;
  final Color background;
  final Color selectedBackground;
  final Color foreground;
  final ValueChanged<String?> onTap;

  const _AdventureOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.icon,
    required this.background,
    required this.selectedBackground,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionChip(
      label: label,
      icon: icon,
      selected: selected,
      background: selected ? selectedBackground : background,
      foreground: selected ? AppColors.cardWhite : foreground,
      onTap: () => onTap(selected ? null : value),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color background;
  final Color foreground;
  final bool fullWidth;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.icon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: fullWidth ? 0 : 52,
            minHeight: 32,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: icon == null ? 13 : 10,
              vertical: 7,
            ),
            child: Row(
              mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13, color: foreground),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: foreground,
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
