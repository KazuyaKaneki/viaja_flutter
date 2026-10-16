import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_camera_viewfinder_sheet.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';

class FeedAddStoryView extends ConsumerStatefulWidget {
  const FeedAddStoryView({super.key});

  @override
  ConsumerState<FeedAddStoryView> createState() => _FeedAddStoryViewState();
}

class _FeedAddStoryViewState extends ConsumerState<FeedAddStoryView> {
  final TextEditingController _captionController = TextEditingController(
    text: 'Sepotong surga di Labuan Bajo 🌊\n#LabuanBajo #ViajaQuest',
  );

  String _selectedImagePath = 'assets/images/feeds/story_background.png';
  bool _isPhotoMode = true;
  bool _isPlayingVideo = false;
  String _selectedAudience = 'Semua orang';

  final List<String> _photoPool = const [
    'assets/images/feeds/story_background.png',
    'assets/images/feeds/destination_pantai_pink.png',
    'assets/images/feeds/feed_danau_toba.png',
    'assets/images/search/coban_rondo_hd.jpg',
    'assets/images/search/kawah_ijen_hd.jpg',
    'assets/images/search/pantai_pink_hd.jpg',
    'assets/images/curuglawe.jpg',
    'assets/images/kotatuasemarang.jpg',
  ];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _onClose() {
    final text = _captionController.text.trim();
    if (text.isNotEmpty &&
        text != 'Sepotong surga di Labuan Bajo 🌊\n#LabuanBajo #ViajaQuest') {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.eventSurfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Simpan sebagai draf?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
          content: Text(
            'Perubahan cerita yang kamu buat belum dibagikan.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.slateTextLight,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                'Buang',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.badgeRed,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _onSaveDraft();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                'Simpan Draf',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onSaveDraft() async {
    await FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message: 'Draf story berhasil disimpan.',
      buttonText: 'Continue',
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }

  void _openGalleryPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateTextLight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Foto Petualangan',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 220,
                child: GridView.builder(
                  itemCount: _photoPool.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final photoPath = _photoPool[index];
                    final isSelected = photoPath == _selectedImagePath;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedImagePath = photoPath;
                        });
                        Navigator.of(bottomSheetContext).pop();
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.brandBlue
                                : AppColors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            photoPath,
                            fit: BoxFit.cover,
                          ),
                        ),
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
  }

  Future<void> _openCameraViewfinder() async {
    final result = await FeedCameraViewfinderSheet.show(context);
    if (result != null) {
      setState(() {
        _selectedImagePath = result.mediaPath;
        _isPhotoMode = !result.isVideo;
        _isPlayingVideo = false;
      });
    }
  }

  void _showEmojiPicker() {
    const emojis = ['🌊', '✨', '🏔️', '🎒', '📸', '🌅', '🌴', '🔥', '📍', '⭐'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (emojiContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sisipkan Emoji Petualangan',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: emojis.map((emoji) {
                    return InkWell(
                      onTap: () {
                        final currentText = _captionController.text;
                        if (currentText.length + emoji.length <= 150) {
                          _captionController.text = '$currentText $emoji';
                        }
                        Navigator.of(emojiContext).pop();
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAudiencePicker() {
    final audienceOptions = [
      {
        'title': 'Semua orang',
        'subtitle': 'Publik • Tayang 24 jam',
        'icon': Icons.language_rounded,
      },
      {
        'title': 'Pengikut saja',
        'subtitle': 'Hanya penjelajah yang mengikutimu',
        'icon': Icons.people_outline_rounded,
      },
      {
        'title': 'Teman dekat',
        'subtitle': 'Lingkaran petualang pilihanmu',
        'icon': Icons.star_outline_rounded,
      },
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateTextLight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Siapa yang bisa melihat story ini?',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 14),
              ...audienceOptions.map((option) {
                final isSelected = option['title'] == _selectedAudience;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandBlue.withValues(alpha: 0.2)
                          : AppColors.eventCardDark,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      option['icon'] as IconData,
                      color: isSelected
                          ? AppColors.brandBlue
                          : AppColors.cardWhite,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    option['title'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  subtitle: Text(
                    option['subtitle'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.brandBlue,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedAudience = option['title'] as String;
                    });
                    Navigator.of(bottomSheetContext).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onShareStory() async {
    final caption = _captionController.text.trim();
    ref.read(feedsViewModelProvider.notifier).addStory(
          imagePath: _selectedImagePath,
          caption: caption.isEmpty ? 'Petualangan baru 🎒 #ViajaQuest' : caption,
          location: 'Labuan Bajo',
          isVideo: !_isPhotoMode,
        );

    await FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message: 'Story berhasil dibagikan! +50 XP',
      buttonText: 'Continue',
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _onClose();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.eventSurfaceDark,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _selectedImagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.eventCardDark,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported_rounded,
                      color: AppColors.slateTextLight,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.black.withValues(alpha: 0.5),
                      AppColors.transparent,
                      AppColors.transparent,
                      AppColors.black.withValues(alpha: 0.6),
                    ],
                    stops: const [0.0, 0.18, 0.55, 1.0],
                  ),
                ),
              ),
            ),
            if (!_isPhotoMode)
              Center(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _isPlayingVideo = !_isPlayingVideo);
                  },
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.cardWhite.withValues(alpha: 0.6),
                        width: 2.5,
                      ),
                    ),
                    child: Icon(
                      _isPlayingVideo
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.cardWhite,
                      size: 40,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: mediaQuery.padding.top + 8,
              left: 12,
              right: 16,
              child: Row(
                children: [
                  Material(
                    color: AppColors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _onClose,
                      borderRadius: BorderRadius.circular(24),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.cardWhite,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Tambah Story',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                  Material(
                    color: AppColors.transparent,
                    child: InkWell(
                      onTap: _onSaveDraft,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Draf',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: mediaQuery.padding.top + 64,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.cardWhite.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isPhotoMode
                          ? Icons.image_outlined
                          : Icons.videocam_outlined,
                      size: 14,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _isPhotoMode ? 'Foto · 1/1' : 'Video · 0:15',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.only(bottom: bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _buildMediaButton(
                            icon: Icons.photo_library_outlined,
                            label: 'Galeri',
                            onTap: _openGalleryPicker,
                          ),
                          const SizedBox(width: 8),
                          _buildMediaButton(
                            icon: Icons.camera_alt_outlined,
                            label: 'Kamera',
                            onTap: _openCameraViewfinder,
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => setState(() => _isPhotoMode = true),
                                child: Text(
                                  'Foto',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: _isPhotoMode
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: _isPhotoMode
                                        ? AppColors.cardWhite
                                        : AppColors.slateTextLight,
                                  ),
                                ),
                              ),
                              Text(
                                '  |  ',
                                style: TextStyle(
                                  color: AppColors.cardWhite.withValues(alpha: 0.4),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _isPhotoMode = false),
                                child: Text(
                                  'Video',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: !_isPhotoMode
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: !_isPhotoMode
                                        ? AppColors.cardWhite
                                        : AppColors.slateTextLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppColors.eventSurfaceDark,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        mediaQuery.padding.bottom + 12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Caption',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.cardWhite,
                                ),
                              ),
                              Text(
                                'Maks. 150 karakter',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.slateTextLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.eventCardDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.eventCardBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _captionController,
                                    maxLength: 150,
                                    maxLines: 2,
                                    buildCounter: (
                                      context, {
                                      required currentLength,
                                      required isFocused,
                                      maxLength,
                                    }) =>
                                        null,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColors.cardWhite,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Tuliskan momen petualanganmu...',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: AppColors.slateTextLight,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.fromLTRB(
                                        12,
                                        10,
                                        12,
                                        10,
                                      ),
                                    ),
                                  ),
                                ),
                                Material(
                                  color: AppColors.transparent,
                                  child: InkWell(
                                    onTap: _showEmojiPicker,
                                    borderRadius: BorderRadius.circular(20),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Icon(
                                        Icons.sentiment_satisfied_rounded,
                                        color: AppColors.cardWhite.withValues(
                                          alpha: 0.8,
                                        ),
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _showAudiencePicker,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.language_rounded,
                                    size: 18,
                                    color: AppColors.cardWhite,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedAudience,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.cardWhite,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Tayang 24 jam',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.slateTextLight,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: AppColors.slateTextLight,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _onShareStory,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandBlue,
                                foregroundColor: AppColors.cardWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'Bagikan Story',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.cardWhite,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: AppColors.brandBlue,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Bagikan momen, lengkapi jejak petualanganmu.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.slateTextLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cardWhite.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.cardWhite),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
