import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class WriteReviewView extends ConsumerWidget {
  final String destinationId;

  const WriteReviewView({required this.destinationId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final destination = viewModel.destinationById(destinationId);
    final draft = state.reviewDraft;
    if (destination == null || draft == null) {
      return const _ReviewDraftUnavailableView();
    }

    return DiscardChangesGuard(
      hasChanges: () {
        final current = ref.read(searchViewModelProvider).reviewDraft;
        return current != null &&
            (current.rating > 0 ||
                current.message.trim().isNotEmpty ||
                current.photos.isNotEmpty);
      },
      child: Scaffold(
        backgroundColor: context.pageBg,
        appBar: AppBar(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.cardWhite,
          elevation: 0,
          centerTitle: true,
          leadingWidth: 64,
          leading: SearchBackButton(
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            'Tulis Ulasan',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        body: ResponsiveCenter(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          children: [
            _ReviewDestinationCard(
              name: destination.name,
              location: destination.location,
              imagePath: destination.imagePath,
            ),
            const SizedBox(height: 24),
            Text(
              'Bagaimana pengalamanmu?',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: context.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Berikan rating untuk destinasi ini',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: context.textMuted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 13),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final value = index + 1.0;
                return IconButton(
                  onPressed: () => viewModel.setDraftRating(value),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    draft.rating >= value
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppColors.rewardAmber,
                    size: 36,
                  ),
                );
              }),
            ),
            if (draft.rating > 0)
              Text(
                _ratingLabel(draft.rating),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: context.isDarkMode
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberText,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 21),
            Row(
              children: [
                Text(
                  'Ulasan Kamu',
                  style: GoogleFonts.poppins(
                    color: context.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Wajib diisi',
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('review-${draft.destinationId}'),
              initialValue: draft.message,
              onChanged: viewModel.setDraftMessage,
              maxLines: 5,
              minLines: 5,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.poppins(
                color: context.textPrimary,
                fontSize: 12,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'Tulis ulasan atau pengalamanmu berkunjung ke sini...',
                hintStyle: GoogleFonts.poppins(
                  color: context.textMuted,
                  fontSize: 11,
                ),
                counterText: '',
                filled: true,
                fillColor: context.cardBg,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: context.brandColor),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${draft.message.length} / 1000',
                style: GoogleFonts.poppins(
                  color: context.textMuted,
                  fontSize: 9,
                ),
              ),
            ),
            const SizedBox(height: 21),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Foto Dokumentasi',
                    style: GoogleFonts.poppins(
                      color: context.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${draft.photos.length} / 4',
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _PhotoAttachments(
              photos: draft.photos,
              onAdd: () => _showPhotoSheet(context, ref),
              onRemove: viewModel.removeDraftPhoto,
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan hingga 4 foto untuk melengkapi ceritamu.',
              style: GoogleFonts.poppins(
                color: context.textMuted,
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 14),
          ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
            decoration: BoxDecoration(
              color: context.cardBg,
              border: Border(top: BorderSide(color: context.borderColor)),
            ),
            child: ResponsiveCenter(
              maxWidth: 720,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      onPressed: state.isSubmittingReview
                          ? null
                          : () => _submit(context, ref),
                      icon: state.isSubmittingReview
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.cardWhite,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 17),
                      label: Text(
                        'Kirim Ulasan',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      'Batal',
                      style: GoogleFonts.poppins(
                        color: context.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _ratingLabel(double rating) {
    if (rating >= 5) return 'Sangat baik';
    if (rating >= 4) return 'Baik';
    if (rating >= 3) return 'Cukup';
    if (rating >= 2) return 'Kurang';
    return 'Buruk';
  }

  static Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final error = await ref
        .read(searchViewModelProvider.notifier)
        .submitReview();
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error, style: GoogleFonts.poppins(fontSize: 12)),
          backgroundColor: AppColors.slateTextDark,
        ),
      );
      return;
    }

    await showReviewSuccessDialog(context);
    if (!context.mounted) return;
    ref.read(searchViewModelProvider.notifier).clearReviewDraft();
    AppNav.pop(context, true);
  }

  static Future<void> _pickReviewPhoto(
    BuildContext sheetContext,
    SearchViewModel viewModel,
    ImageSource source,
  ) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null || !sheetContext.mounted) return;
      final cropped = await AppImageCropScreen.crop(
        sheetContext,
        sourcePath: file.path,
        title: 'Potong Foto Ulasan',
      );
      if (cropped != null) {
        viewModel.addDraftPhoto(cropped);
      }
    } catch (_) {}
  }

  static void _showPhotoSheet(BuildContext context, WidgetRef ref) {
    showViajaBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBg,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(searchViewModelProvider);
            final draft = state.reviewDraft;
            final viewModel = ref.read(searchViewModelProvider.notifier);
            final photos = draft?.photos ?? const <String>[];
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.borderLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Tambah Foto Perjalanan',
                    style: GoogleFonts.poppins(
                      color: context.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${draft?.photos.length ?? 0} / 4 foto dipilih',
                    style: GoogleFonts.poppins(
                      color: context.textMuted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickReviewPhoto(
                            context,
                            viewModel,
                            ImageSource.camera,
                          ),
                          icon: const Icon(
                            Icons.photo_camera_outlined,
                            size: 17,
                          ),
                          label: Text(
                            'Kamera',
                            style: GoogleFonts.poppins(fontSize: 10),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.brandColor,
                            side: BorderSide(
                              color: context.borderColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickReviewPhoto(
                            context,
                            viewModel,
                            ImageSource.gallery,
                          ),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 17,
                          ),
                          label: Text(
                            'Galeri',
                            style: GoogleFonts.poppins(fontSize: 10),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.brandColor,
                            side: BorderSide(color: context.brandColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: photos.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final path = photos[index];
                      final selected = draft?.photos.contains(path) ?? false;
                      return Material(
                        borderRadius: BorderRadius.circular(11),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            if (selected) {
                              viewModel.removeDraftPhoto(path);
                            } else if (!viewModel.addDraftPhoto(path)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Maksimal 4 foto.',
                                    style: GoogleFonts.poppins(fontSize: 11),
                                  ),
                                  backgroundColor: AppColors.slateTextDark,
                                ),
                              );
                            }
                          },
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AppImagePath.image(
                                path,
                                fit: BoxFit.cover,
                              ),
                              if (selected)
                                Container(
                                  color: AppColors.brandBlue.withValues(
                                    alpha: 0.35,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.cardWhite,
                                    size: 24,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => AppNav.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                      ),
                      child: Text(
                        'Selesai',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReviewDestinationCard extends StatelessWidget {
  final String name;
  final String location;
  final String imagePath;

  const _ReviewDestinationCard({
    required this.name,
    required this.location,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: DestinationImage(
              imagePath: imagePath,
              width: 68,
              height: 58,
              fit: BoxFit.cover,
              iconSize: 26,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: context.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_rounded,
            color: AppColors.successGreen,
            size: 19,
          ),
        ],
      ),
    );
  }
}

class _PhotoAttachments extends StatelessWidget {
  final List<String> photos;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  const _PhotoAttachments({
    required this.photos,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        ...photos.map(
          (path) => SizedBox(
            width: 68,
            height: 68,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: path.startsWith('assets/')
                      ? Image.asset(
                          path,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                        )
                      : AppImagePath.image(
                          path,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: InkWell(
                    onTap: () => onRemove(path),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.slateTextDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.cardWhite,
                        size: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (photos.length < 4)
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    color: context.brandColor,
                    size: 23,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tambah',
                    style: GoogleFonts.poppins(
                      color: context.brandColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ReviewDraftUnavailableView extends StatelessWidget {
  const _ReviewDraftUnavailableView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        leadingWidth: 64,
        leading: const SearchBackButton(),
      ),
      body: Center(
        child: Text(
          'Form ulasan tidak tersedia.',
          style: GoogleFonts.poppins(color: context.textSecondary),
        ),
      ),
    );
  }
}

Future<void> showReviewSuccessDialog(BuildContext context) {
  final reducedMotion = AppMotion.isReducedMotion(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Ulasan berhasil dikirim',
    barrierColor: AppColors.transparent,
    transitionDuration: reducedMotion
        ? const Duration(milliseconds: 140)
        : AppMotion.dialogDuration,
    pageBuilder: (dialogContext, animation, secondaryAnimation) =>
        SizedBox.expand(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: ColoredBox(
              color: AppColors.slateTextDark.withValues(alpha: 0.2),
              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: _ReviewSuccessDialog(
                      onContinue: () => AppNav.pop(dialogContext),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
        reverseCurve: AppMotion.easeOut,
      );
      final fade = FadeTransition(opacity: curved, child: child);
      if (reducedMotion) return fade;
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: fade,
        ),
      );
    },
  );
}

class _ReviewSuccessDialog extends StatelessWidget {
  final VoidCallback onContinue;

  const _ReviewSuccessDialog({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ViajaLottie(
              asset: ViajaLottieAssets.successCheck,
              width: 84,
              height: 84,
              repeat: false,
              fallback: Icon(
                Icons.check_circle_rounded,
                color: AppColors.successGreen,
                size: 64,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.16)
                    : AppColors.successGreenPastel,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Berhasil',
                style: GoogleFonts.poppins(
                  color: context.isDarkMode
                      ? AppColors.successGreen
                      : AppColors.successGreenText,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Ulasan berhasil dikirim',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: context.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Terima kasih sudah berbagi pengalaman. Ulasanmu sekarang tampil di destinasi ini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: context.textMuted,
                fontSize: 11,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: FilledButton(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  'Lanjutkan',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
