import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class FeedReportUserView extends ConsumerStatefulWidget {
  final FeedOtherUserProfile profile;

  const FeedReportUserView({super.key, required this.profile});

  @override
  ConsumerState<FeedReportUserView> createState() => _FeedReportUserViewState();
}

class _FeedReportUserViewState extends ConsumerState<FeedReportUserView> {
  int _selectedReasonIndex = 0;
  final TextEditingController _descController = TextEditingController();
  final List<String> _attachedEvidence = [];
  bool _isSubmitting = false;

  final List<String> _reasons = const [
    'Akun Palsu / Peniruan Identitas',
    'Ujaran Kebencian / Pelecehan',
    'Spam atau Penipuan Komersial',
    'Foto Profil Tidak Pantas',
    'Alasan Lainnya',
  ];

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_isSubmitting) return;
    final selectedReason = _reasons[_selectedReasonIndex];
    final details = _descController.text.trim();
    setState(() => _isSubmitting = true);

    try {
      await ref
          .read(apiClientProvider)
          .post(
            ApiConstants.reportUsers,
            body: <String, dynamic>{
              'user_id': widget.profile.id,
              'reason': selectedReason,
              if (details.isNotEmpty) 'details': details,
            },
          );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      FeedDialogs.showSuccess(
        context: context,
        title: 'Sukses',
        message:
            'Laporan untuk "$selectedReason" terhadap ${widget.profile.name} berhasil dikirim. Terima kasih telah menjaga kenyamanan komunitas.',
        buttonText: 'Selesai',
        onContinue: () {
          AppNav.pop(context);
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message, style: GoogleFonts.poppins(fontSize: 12)),
          backgroundColor: AppColors.badgeRed,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengirim laporan. Periksa koneksi kamu lalu coba lagi.',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          backgroundColor: AppColors.badgeRed,
        ),
      );
    }
  }

  Future<void> _addEvidence() async {
    final path = await FeedMediaPickerHelper.showSourceSelectorSheet(
      context,
      title: 'Pilih Bukti Foto',
    );
    if (path != null && mounted) {
      if (!_attachedEvidence.contains(path)) {
        setState(() {
          _attachedEvidence.add(path);
        });
      }
    }
  }

  void _removeEvidence(int index) {
    setState(() {
      _attachedEvidence.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.brandBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: context.pageBg,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: ResponsiveCenter(
                  maxWidth: 680,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildUserPreview(),
                      const SizedBox(height: 16),
                      _buildReasonsSection(),
                      const SizedBox(height: 16),
                      _buildDescriptionField(),
                      const SizedBox(height: 16),
                      _buildUploadSection(),
                      const SizedBox(height: 24),
                      _buildSubmitButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(24, topPadding + 10, 24, 16),
      child: ResponsiveCenter(
        maxWidth: 680,
        child: SizedBox(
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'Laporkan Penjelajah',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: FeedBackButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          FeedAvatar(imagePath: widget.profile.avatarPath, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.profile.name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ViajaChip(
                      label: widget.profile.level,
                      backgroundColor: context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      textColor: context.isDarkMode
                          ? context.brandColor
                          : AppColors.brandBlueDark,
                      fontSize: 10,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  widget.profile.handle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.profile.bio.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    widget.profile.bio,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: context.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alasan Pelaporan',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(_reasons.length, (index) {
          final isSelected = _selectedReasonIndex == index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedReasonIndex = index;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel.withValues(alpha: 0.35))
                      : context.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? context.brandColor
                        : context.borderColor,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? context.brandColor
                          : context.textMuted,
                      size: 19,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _reasons[index],
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catatan Tambahan (Opsional)',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descController,
          maxLines: 3,
          maxLength: 300,
          decoration: InputDecoration(
            counterText: '',
            hintText: 'Tuliskan detail jika diperlukan...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
            fillColor: context.cardBg,
            filled: true,
            contentPadding: const EdgeInsets.all(12),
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
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bukti Foto (Opsional)',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ..._attachedEvidence.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildThumbnailCard(
                  imagePath: entry.value,
                  onRemove: () => _removeEvidence(entry.key),
                ),
              ),
            ),
            if (_attachedEvidence.length < 2)
              InkWell(
                onTap: _addEvidence,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.brandColor),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: context.brandColor,
                          size: 20,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '+ Bukti',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildThumbnailCard({
    required String imagePath,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.borderColor),
            image: DecorationImage(
              image: FeedMediaPickerHelper.getImageProvider(imagePath),
              fit: BoxFit.cover,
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
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.cardWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Text(
          'Kirim Laporan',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
    );
  }
}
