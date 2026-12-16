import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/multipart_file_helper.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class LaporanMasalahView extends ConsumerStatefulWidget {
  final ExplorationDestination? initialDestination;

  const LaporanMasalahView({super.key, this.initialDestination});

  @override
  ConsumerState<LaporanMasalahView> createState() => _LaporanMasalahViewState();
}

class _LaporanMasalahViewState extends ConsumerState<LaporanMasalahView> {
  int _selectedPriority = 1;
  final TextEditingController _descController = TextEditingController();
  final List<String> _attachments = [];
  bool _showDescError = false;
  bool _isSubmitting = false;
  bool _isSent = false;

  ExplorationDestination? _selectedDestination;
  bool _hasPickedDestinationManually = false;

  static const int _maxAttachments = 1;
  static const int _minDescLength = 15;

  @override
  void initState() {
    super.initState();
    _selectedDestination = widget.initialDestination;
    if (_selectedDestination == null) {
      Future.microtask(_resolveNearestDestination);
    }
  }

  /// Destinasi terdekat yang terisi otomatis tidak dihitung sebagai isian.
  bool _hasChanges() =>
      !_isSent &&
      (_descController.text.trim().isNotEmpty ||
          _attachments.isNotEmpty ||
          _selectedPriority != 1 ||
          _hasPickedDestinationManually);

  void _resolveNearestDestination() {
    if (!mounted || _hasPickedDestinationManually) return;
    final candidates = _availableDestinations();
    if (candidates.isEmpty) return;
    final withServerId = candidates.where((d) => d.serverId != null).toList();
    final pool = withServerId.isNotEmpty ? withServerId : candidates;
    setState(() {
      _selectedDestination = pool.first;
    });
  }

  List<ExplorationDestination> _availableDestinations() {
    final fix = ref.read(userLocationProvider).effectiveFix;
    final all = ref
        .read(explorationRepositoryProvider)
        .getAllDestinations(
          userLatitude: fix.latitude,
          userLongitude: fix.longitude,
        );
    final sorted = List<ExplorationDestination>.from(all)
      ..sort(
        (a, b) => (a.distanceMeters ?? double.infinity).compareTo(
          b.distanceMeters ?? double.infinity,
        ),
      );
    return sorted;
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _addAttachment() async {
    if (_attachments.length >= _maxAttachments) {
      _showSnack('Maksimal $_maxAttachments foto bukti.');
      return;
    }
    final path = await FeedMediaPickerHelper.showSourceSelectorSheet(
      context,
      title: 'Unggah Bukti Laporan',
    );
    if (path == null || !mounted) return;
    setState(() => _attachments.add(path));
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
  }

  void _showSnack(String message, {Color? background}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 12)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: background ??
            (context.isDarkMode ? context.elevatedBg : AppColors.slateTextDark),
      ),
    );
  }

  Future<void> _showDestinationPicker() async {
    final destinations = _availableDestinations();
    final searchController = TextEditingController();
    final picked =
        await showViajaAdaptivePicker<
          ({ExplorationDestination? dest, bool clear})
        >(
          context: context,
          maxDialogWidth: 500,
          builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final query = searchController.text.trim().toLowerCase();
            final filtered = destinations.where((d) {
              if (query.isEmpty) return true;
              return d.name.toLowerCase().contains(query) ||
                  d.address.toLowerCase().contains(query);
            }).toList();

            return SafeArea(
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.65,
                minChildSize: 0.4,
                maxChildSize: 0.9,
                builder: (_, scrollController) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ctx.borderColor,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Pilih Destinasi Terkait',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ctx.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: searchController,
                        onChanged: (_) => setSheetState(() {}),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: ctx.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari nama atau lokasi destinasi...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            color: ctx.textMuted,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: ctx.textMuted,
                          ),
                          filled: true,
                          fillColor: ctx.subtleBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: ctx.borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: ctx.borderColor),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: ctx.isDarkMode
                              ? ctx.brandColor.withValues(alpha: 0.16)
                              : AppColors.skyBlueBadge,
                          child: Icon(
                            Icons.public_rounded,
                            color: ctx.brandColor,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Umum / Sistem (Tanpa Destinasi)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ctx.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Untuk kendala aplikasi, akun, atau laporan umum',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: ctx.textMuted,
                          ),
                        ),
                        onTap: () =>
                            AppNav.pop(sheetCtx, (dest: null, clear: true)),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'Destinasi tidak ditemukan.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: ctx.textMuted,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (_, index) {
                                  final item = filtered[index];
                                  final isSelected =
                                      _selectedDestination?.id == item.id;
                                  final distance = item.distanceMeters != null
                                      ? HaversineDistanceCalculator.formatDistance(
                                          item.distanceMeters!,
                                        )
                                      : null;
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      Icons.location_on_rounded,
                                      color: isSelected
                                          ? ctx.brandColor
                                          : ctx.textMuted,
                                    ),
                                    title: Text(
                                      item.name,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: ctx.textPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      distance != null
                                          ? '$distance • ${item.address}'
                                          : item.address,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: ctx.textMuted,
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? Icon(
                                            Icons.check_circle_rounded,
                                            color: ctx.brandColor,
                                            size: 20,
                                          )
                                        : null,
                                    onTap: () => AppNav.pop(
                                      sheetCtx,
                                      (dest: item, clear: false),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    searchController.dispose();
    if (picked == null || !mounted) return;
    setState(() {
      _hasPickedDestinationManually = true;
      _selectedDestination = picked.clear ? null : picked.dest;
    });
  }

  Future<void> _submitReport() async {
    if (_isSubmitting) return;
    final description = _descController.text.trim();
    if (description.length < _minDescLength) {
      setState(() => _showDescError = true);
      _showSnack(
        'Jelaskan kendala minimal $_minDescLength karakter agar tim kurator dapat menindaklanjuti.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final priority = _selectedPriority + 1;
    final serverId = _selectedDestination?.serverId;
    final apiClient = ref.read(apiClientProvider);

    try {
      final Object? response;
      if (_attachments.isNotEmpty) {
        final photoFile = await multipartFileFromPathOrWeb(
          'photo',
          _attachments.first,
        );
        response = await apiClient.postMultipart(
          ApiConstants.issueReports,
          fields: <String, String>{
            'description': description,
            'priority': '$priority',
            if (serverId != null) 'destination_id': '$serverId',
          },
          files: [photoFile],
        );
      } else {
        response = await apiClient.post(
          ApiConstants.issueReports,
          body: <String, dynamic>{
            'description': description,
            'priority': priority,
            'destination_id': ?serverId,
          },
        );
      }

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _isSent = true;
      final serverMessage = response is Map<String, dynamic>
          ? response['message']?.toString()
          : null;
      await ProfileDialogs.showSuccess(
        context: context,
        title: 'Laporan Terkirim',
        message: (serverMessage != null && serverMessage.trim().isNotEmpty)
            ? serverMessage
            : 'Laporan kamu berhasil dikirim dan akan ditinjau tim Viaja.',
        buttonText: 'Tutup',
        onContinue: () {
          if (mounted) AppNav.pop(context);
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnack(e.message, background: AppColors.badgeRed);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnack(
        'Gagal mengirim laporan. Periksa koneksi internet kamu.',
        background: AppColors.badgeRed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      child: Scaffold(
        backgroundColor: context.isDarkMode ? context.pageBg : AppColors.white,
        appBar: AppBar(
          backgroundColor: context.isDarkMode ? context.cardBg : AppColors.white,
          elevation: 0,
          surfaceTintColor: AppColors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: context.textPrimary,
              size: 20,
            ),
          ),
          title: Text(
            'Lapor Masalah',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: ResponsiveCenter(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBanner(),
                const SizedBox(height: 18),
                _buildDestinationField(),
                const SizedBox(height: 18),
                _buildDescriptionField(),
                const SizedBox(height: 18),
                _buildUploadSection(),
                const SizedBox(height: 18),
                _buildPrioritySection(),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('laporan-submit-button'),
                    onPressed: _isSubmitting ? null : _submitReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonBlue,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            'Kirim Laporan',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: context.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Laporanmu akan ditinjau tim kurator Viaja! dalam waktu maks. 1x24 jam.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.buttonBlue.withValues(alpha: 0.16)
            : AppColors.skyBlueBadge,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.isDarkMode
              ? context.brandColor.withValues(alpha: 0.35)
              : AppColors.brandBluePastel,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.buttonBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'PATROLI KOMUNITAS',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bantu Kami Menjaga Ekosistem Viaja!',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Laporkan kendala geofence, konten tidak pantas, atau anomali sistem demi petualangan yang aman dan nyaman.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.buttonBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              size: 28,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationField() {
    final dest = _selectedDestination;
    final distanceLabel = dest?.distanceMeters != null
        ? HaversineDistanceCalculator.formatDistance(dest!.distanceMeters!)
        : null;
    final String sourceNote;
    if (dest == null) {
      sourceNote = 'Laporan umum / sistem (tanpa destinasi spesifik)';
    } else if (_hasPickedDestinationManually) {
      sourceNote = distanceLabel != null
          ? 'Dipilih manual • Jarak $distanceLabel'
          : 'Dipilih manual';
    } else if (widget.initialDestination != null) {
      sourceNote = 'Dipilih dari detail destinasi';
    } else {
      sourceNote = distanceLabel != null
          ? 'Terdekat dari GPS ($distanceLabel)'
          : 'Terdekat dari GPS';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DESTINASI TERKAIT',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.textMuted,
                letterSpacing: 0.5,
              ),
            ),
            InkWell(
              key: const ValueKey('laporan-change-destination'),
              onTap: _showDestinationPicker,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'Ubah',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.brandColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _showDestinationPicker,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.subtleBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      dest == null
                          ? Icons.public_rounded
                          : Icons.location_on_rounded,
                      color: context.brandColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dest?.name ?? 'Umum / Sistem',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.textMuted,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.16)
                        : AppColors.skyBlueBadge,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    sourceNote,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'JELASKAN KENDALA SECARA RINCI *',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_descController.text.length}/500',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: context.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('laporan-description-field'),
          controller: _descController,
          maxLines: 4,
          maxLength: 500,
          onChanged: (_) => setState(() => _showDescError = false),
          decoration: InputDecoration(
            counterText: '',
            errorText: _showDescError
                ? 'Minimal $_minDescLength karakter'
                : null,
            hintText:
                'Ceritakan kendala yang kamu temukan di lapangan, misalnya radius terlalu sempit atau jalur ditutup...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
            fillColor: context.subtleBg,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.brandColor),
            ),
          ),
          style: GoogleFonts.poppins(fontSize: 12, color: context.textPrimary),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'UNGGAH BUKTI FOTO / TANGKAPAN LAYAR (OPSIONAL)',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < _attachments.length; i++)
              _buildThumbnailCard(
                filename: _attachments[i].split(RegExp(r'[\\/]')).last,
                imagePath: _attachments[i],
                onRemove: () => _removeAttachment(i),
              ),
            if (_attachments.length < _maxAttachments)
              InkWell(
                key: const ValueKey('laporan-add-photo-button'),
                onTap: _addAttachment,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: context.subtleBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.brandColor,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_rounded,
                          color: context.brandColor,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+ Tambah\nFoto',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Format JPG, PNG maks. 5MB. Membantu tim kurator memvalidasi lebih cepat.',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: context.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailCard({
    required String filename,
    required String imagePath,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slateBorder),
            image: DecorationImage(
              image: FeedMediaPickerHelper.getImageProvider(imagePath),
              fit: BoxFit.cover,
            ),
          ),
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.black.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(11),
              ),
            ),
            child: Text(
              filename,
              style: GoogleFonts.poppins(fontSize: 8, color: AppColors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            color: AppColors.black.withValues(alpha: 0.54),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.close_rounded,
                  size: 12,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySection() {
    final priorities = [
      {'title': 'Rendah', 'subtitle': 'Typo / Kosmetik'},
      {'title': 'Sedang', 'subtitle': 'Pin Bergeser'},
      {'title': 'Mendesak', 'subtitle': 'Jalur Bahaya/Tutup'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TINGKAT PRIORITAS',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(priorities.length, (index) {
            final p = priorities[index];
            final isSelected = _selectedPriority == index;

            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: index < priorities.length - 1 ? 8 : 0,
                ),
                child: Material(
                  color: isSelected
                      ? (context.isDarkMode
                            ? context.brandColor.withValues(alpha: 0.18)
                            : AppColors.skyBlueBadge)
                      : context.subtleBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        _selectedPriority = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? context.brandColor
                              : context.borderColor,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            p['title']!,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? context.brandColor
                                  : context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p['subtitle']!,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: context.textMuted,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
