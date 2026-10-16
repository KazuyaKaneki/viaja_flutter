import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';

class FeedReportPostView extends StatefulWidget {
  final FeedPost post;

  const FeedReportPostView({
    super.key,
    required this.post,
  });

  @override
  State<FeedReportPostView> createState() => _FeedReportPostViewState();
}

class _FeedReportPostViewState extends State<FeedReportPostView> {
  int _selectedReasonIndex = 0;
  final TextEditingController _descController = TextEditingController();
  final List<String> _attachedEvidence = ['assets/images/laporan_bukti_tangkapan.png'];

  final List<Map<String, String>> _reasons = const [
    {
      'title': 'Foto Aneh / Tidak Pantas',
      'subtitle': 'Foto vulgar, kekerasan, gambar terdistorsi, atau melanggar norma komunitas',
    },
    {
      'title': 'Informasi Menyesatkan / Hoaks',
      'subtitle': 'Foto atau informasi rute dan lokasi palsu yang tidak sesuai tempat aslinya',
    },
    {
      'title': 'Spam / Penipuan Komersial',
      'subtitle': 'Promosi tidak sah, tautan mencurigakan, atau postingan bot berulang',
    },
    {
      'title': 'Pelecehan / Ujaran Kebencian',
      'subtitle': 'Konten yang menyerang, merundung, mendiskriminasi, atau mengancam',
    },
    {
      'title': 'Pelanggaran Hak Cipta / Lainnya',
      'subtitle': 'Menggunakan karya atau foto milik orang lain tanpa izin atau keluhan lain',
    },
  ];

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  void _submitReport() {
    final selectedReason = _reasons[_selectedReasonIndex]['title'] ?? 'Laporan Postingan';
    final customDesc = _descController.text.trim();
    final message = customDesc.isEmpty
        ? 'Laporan untuk kategori "$selectedReason" berhasil dikirim. Terima kasih telah menjaga kenyamanan komunitas Viaja!'
        : 'Laporan "$selectedReason" berhasil dikirim. Terima kasih telah menjaga kenyamanan komunitas Viaja!';

    FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message: message,
      buttonText: 'Continue',
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }

  void _addEvidence() {
    if (!_attachedEvidence.contains('assets/images/laporan_bukti_jalur.png')) {
      setState(() {
        _attachedEvidence.add('assets/images/laporan_bukti_jalur.png');
      });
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
        backgroundColor: AppColors.pageBackground,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBanner(),
                    const SizedBox(height: 16),
                    _buildPostPreview(),
                    const SizedBox(height: 16),
                    _buildReasonsSection(),
                    const SizedBox(height: 16),
                    _buildDescriptionField(),
                    const SizedBox(height: 16),
                    _buildUploadSection(),
                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                    const SizedBox(height: 14),
                    _buildNoticeFooter(),
                  ],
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
      padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 16),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'Laporkan Postingan',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: AppColors.cardWhite,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => Navigator.of(context).maybePop(),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.navyDarkText,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'PATROLI KOMUNITAS',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.brandBlueDark,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Bantu Kami Menjaga Komunitas Feeds!',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navyDarkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Laporkan kendala foto aneh/tidak pantas, konten menyesatkan, atau pelanggaran etika demi ekosistem penjelajah yang aman dan nyaman.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'POSTINGAN YANG DILAPORKAN',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slateBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.post.imagePath,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 64,
                    height: 64,
                    color: AppColors.slateDivider,
                    child: const Icon(
                      Icons.image_not_supported_rounded,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        FeedAvatar(
                          imagePath: widget.post.avatarPath,
                          size: 22,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.post.author,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navyDarkText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.post.level,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandBlueDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.post.title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDarkText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 13,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            widget.post.location,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
      ],
    );
  }

  Widget _buildReasonsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PILIH ALASAN LAPORAN *',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(_reasons.length, (index) {
          final isSelected = _selectedReasonIndex == index;
          final reason = _reasons[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedReasonIndex = index;
                });
              },
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brandBluePastel.withValues(alpha: 0.35)
                      : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandBlue
                        : AppColors.slateBorder,
                    width: isSelected ? 1.6 : 1,
                  ),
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
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.brandBlue
                          : AppColors.slateTextLight,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reason['title']!,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.navyDarkText
                                  : AppColors.slateTextDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reason['subtitle']!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
                              height: 1.3,
                            ),
                          ),
                        ],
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'JELASKAN KENDALA SECARA RINCI *',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextMuted,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              '${_descController.text.length}/500',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.slateTextLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descController,
          maxLines: 4,
          maxLength: 500,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            counterText: '',
            hintText:
                'Ceritakan rincian kendala atau kejanggalan yang kamu temukan pada postingan ini...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextLight,
            ),
            fillColor: AppColors.cardWhite,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.slateBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.slateBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.brandBlue),
            ),
          ),
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.navyDarkText,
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
          'UNGGAH BUKTI FOTO / TANGKAPAN LAYAR (OPSIONAL)',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ..._attachedEvidence.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildThumbnailCard(
                  filename: entry.value.contains('jalur')
                      ? 'bukti_jalur.jpg'
                      : 'tangkapan_layar.png',
                  imagePath: entry.value,
                  onRemove: () => _removeEvidence(entry.key),
                ),
              ),
            ),
            if (_attachedEvidence.length < 2)
              InkWell(
                onTap: _addEvidence,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.brandBlue,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowLight,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_rounded,
                          color: AppColors.brandBlue,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+ Tambah\nBukti',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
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
            color: AppColors.slateTextLight,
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
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.slateBorder),
            image: DecorationImage(
              image: AssetImage(imagePath),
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
                bottom: Radius.circular(13),
              ),
            ),
            child: Text(
              filename,
              style: GoogleFonts.poppins(
                fontSize: 8,
                color: AppColors.cardWhite,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.54),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 12,
                color: AppColors.cardWhite,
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
      height: 52,
      child: ElevatedButton(
        onPressed: _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.cardWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          'Kirim Laporan',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.access_time_rounded,
          size: 14,
          color: AppColors.slateTextMuted,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Laporanmu akan ditinjau tim kurator Viaja! dalam waktu maks. 1x24 jam.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
        ),
      ],
    );
  }
}
