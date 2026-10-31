import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';

class LaporanMasalahView extends StatefulWidget {
  const LaporanMasalahView({super.key});

  @override
  State<LaporanMasalahView> createState() => _LaporanMasalahViewState();
}

class _LaporanMasalahViewState extends State<LaporanMasalahView> {
  int _selectedPriority = 1;
  final TextEditingController _descController = TextEditingController();
  final List<String> _attachments = [
    'assets/images/laporan_bukti_jalur.png',
    'assets/images/laporan_bukti_tangkapan.png',
  ];
  bool _showDescError = false;

  static const int _maxAttachments = 3;
  static const int _minDescLength = 15;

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
        backgroundColor: background ?? AppColors.slateTextDark,
      ),
    );
  }

  void _submitReport() {
    if (_descController.text.trim().length < _minDescLength) {
      setState(() => _showDescError = true);
      _showSnack(
        'Jelaskan kendala minimal $_minDescLength karakter agar tim kurator dapat menindaklanjuti.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final priorities = ['Rendah', 'Sedang', 'Mendesak'];
    _showSnack(
      'Laporan prioritas ${priorities[_selectedPriority]} berhasil dikirim. Terima kasih telah berkontribusi!',
      background: AppColors.successGreenAlt,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.slateTextDark,
            size: 20,
          ),
        ),
        title: Text(
          'Lapor Masalah',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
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
                onPressed: _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonBlue,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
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
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppColors.slateTextLight,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Laporanmu akan ditinjau tim kurator Viaja! dalam waktu maks. 1x24 jam.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.skyBlueBadge,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brandBluePastel),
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
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Laporkan kendala geofence, konten tidak pantas, atau anomali sistem demi petualangan yang aman dan nyaman.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Image.asset(
            'assets/images/laporan_banner.png',
            width: 76,
            height: 76,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DESTINASI TERKAIT *',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.pageBackgroundAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.buttonBlue,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ranu Kumbolo, Gn. Semeru',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.skyBlueBadge,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Terdeteksi Otomatis: Lat -8.0138, Long 112.9238',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.buttonBlue,
                  ),
                ),
              ),
            ],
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
        const SizedBox(height: 6),
        TextField(
          controller: _descController,
          maxLines: 4,
          maxLength: 500,
          onChanged: (_) => setState(() => _showDescError = false),
          decoration: InputDecoration(
            counterText: '',
            errorText: _showDescError
                ? 'Minimal $_minDescLength karakter'
                : null,
            hintText: 'Ceritakan kendala yang kamu temukan di lapangan, misalnya radius terlalu sempit atau jalur ditutup...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextLight,
            ),
            fillColor: AppColors.pageBackgroundAlt,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.slateBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.slateBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.buttonBlue),
            ),
          ),
          style: GoogleFonts.poppins(fontSize: 12),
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
                onTap: _addAttachment,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.pageBackgroundAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.buttonBlue,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_rounded,
                          color: AppColors.buttonBlue,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+ Tambah\nFoto',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.buttonBlue,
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
            color: AppColors.slateTextMuted,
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
                      ? AppColors.skyBlueBadge
                      : AppColors.pageBackgroundAlt,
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
                              ? AppColors.buttonBlue
                              : AppColors.slateBorder,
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
                                  ? AppColors.buttonBlue
                                  : AppColors.slateTextDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p['subtitle']!,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: AppColors.slateTextMuted,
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
