import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_route_map_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_success_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

class ContributorGpsManageView extends ConsumerStatefulWidget {
  const ContributorGpsManageView({super.key});

  @override
  ConsumerState<ContributorGpsManageView> createState() =>
      _ContributorGpsManageViewState();
}

class _ContributorGpsManageViewState
    extends ConsumerState<ContributorGpsManageView> {
  String _selectedQuickPoi = 'Sumber Air';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
          ),
        ),
        title: Text(
          'Kelola Titik GPS & Waypoint',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.infoCyanPastel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.infoCyanPastel),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.infoCyanDark,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perhatian Perubahan Koordinat & Jarak',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.infoCyanText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Perubahan pada koordinat GPS atau jarak rute akan memicu peninjauan ulang oleh tim kurator sebelum dipublikasikan kembali.',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.infoCyanText,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      size: 18,
                      color: AppColors.brandBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Peta Interactive & Jalur (Route)',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successGreenPastel,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: AppColors.successGreenDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Jalur Terhubung',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.successGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ContributorRouteMapWidget(
              pois: state.pois,
              height: 240,
              onMapTap: (point) =>
                  _showAddPoiDialog(context, initialLatLng: point),
            ),
            const SizedBox(height: 16),
            Text(
              'Tambah Quick POI',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    [
                      'Pos Perizinan / Gate',
                      'Sumber Air',
                      'Shelter / Pos Istirahat',
                    ].map((poiType) {
                      final isSelected = _selectedQuickPoi == poiType;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            isSelected ? '✓ $poiType' : poiType,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.brandBlue
                                  : AppColors.slateTextMedium,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.brandBluePastel,
                          backgroundColor: AppColors.cardWhite,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.brandBlue
                                : AppColors.slateBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (val) {
                            if (val) {
                              setState(() => _selectedQuickPoi = poiType);
                            }
                          },
                        ),
                      );
                    }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Titik Koordinat Ditambahkan',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${state.pois.length} POI',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _showAddPoiDialog(context),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 14,
                    color: AppColors.brandBlue,
                  ),
                  label: Text(
                    'Manual POI',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.pois.length,
              separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final poi = state.pois[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: poi.isPrimary
                          ? AppColors.brandBlue
                          : AppColors.slateBorder,
                      width: poi.isPrimary ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          poi.name.contains('Puncak')
                              ? Icons.terrain_rounded
                              : poi.name.contains('Air')
                              ? Icons.water_drop_rounded
                              : poi.name.contains('Camp')
                              ? Icons.night_shelter_rounded
                              : Icons.flag_rounded,
                          size: 20,
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    poi.name,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateTextDark,
                                    ),
                                  ),
                                ),
                                if (poi.isPrimary)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandBluePastel,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Utama',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandBlue,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  '${poi.type} • ',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.slateTextMuted,
                                  ),
                                ),
                                Text(
                                  '${poi.elevationMdpl} mdpl',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'GPS: ${poi.lat}, ${poi.lng}',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: index > 0
                                ? () => ref
                                      .read(
                                        contributorViewModelProvider.notifier,
                                      )
                                      .movePoiUp(index)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: index > 0
                                    ? AppColors.pageBackground
                                    : AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 22,
                                color: index > 0
                                    ? AppColors.brandBlue
                                    : AppColors.slateBorder,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: index < state.pois.length - 1
                                ? () => ref
                                      .read(
                                        contributorViewModelProvider.notifier,
                                      )
                                      .movePoiDown(index)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: index < state.pois.length - 1
                                    ? AppColors.pageBackground
                                    : AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 22,
                                color: index < state.pois.length - 1
                                    ? AppColors.brandBlue
                                    : AppColors.slateBorder,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  ContributorSuccessSheet.show(
                    context,
                    message: 'Rute Berhasil Disimpan',
                    onContinue: () => Navigator.of(context).pop(),
                  );
                },
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                label: Text(
                  'Simpan Rute',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Batalkan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPoiDialog(BuildContext context, {LatLng? initialLatLng}) {
    final nameCtrl = TextEditingController(text: 'Pos Baru');
    final typeCtrl = TextEditingController(text: _selectedQuickPoi);
    final eleCtrl = TextEditingController(text: '1200');
    final latCtrl = TextEditingController(
      text: initialLatLng != null
          ? initialLatLng.latitude.toStringAsFixed(4)
          : '-8.3850',
    );
    final lngCtrl = TextEditingController(
      text: initialLatLng != null
          ? initialLatLng.longitude.toStringAsFixed(4)
          : '116.4180',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: AppColors.cardWhite,
          title: Text(
            'Tambah Titik Koordinat',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nama Pos / Waypoint',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: nameCtrl,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tipe / Kategori',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: typeCtrl,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Elevasi (mdpl)',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: eleCtrl,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Latitude',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: latCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.poppins(fontSize: 12),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.pageBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.slateBorder,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Longitude',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: lngCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.poppins(fontSize: 12),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.pageBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.slateBorder,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Batal',
                style: GoogleFonts.poppins(
                  color: AppColors.slateTextMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim().isEmpty
                    ? 'Pos Titik Baru'
                    : nameCtrl.text.trim();
                final type = typeCtrl.text.trim().isEmpty
                    ? 'Waypoint'
                    : typeCtrl.text.trim();
                final ele = int.tryParse(eleCtrl.text) ?? 1000;
                final lat = double.tryParse(latCtrl.text) ?? -8.3850;
                final lng = double.tryParse(lngCtrl.text) ?? 116.4180;
                final newPoi = ContributorPoi(
                  id: 'poi-${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  type: type,
                  elevationMdpl: ele,
                  lat: lat,
                  lng: lng,
                );
                ref.read(contributorViewModelProvider.notifier).addPoi(newPoi);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.successGreenDark,
                    content: Text(
                      'Titik koordinat berhasil ditambahkan ke rute.',
                      style: GoogleFonts.poppins(color: AppColors.cardWhite),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Tambahkan',
                style: GoogleFonts.poppins(
                  color: AppColors.cardWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
