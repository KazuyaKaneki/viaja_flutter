import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class EventManualCodeDialog extends StatefulWidget {
  final String? locationName;

  const EventManualCodeDialog({super.key, this.locationName});

  static Future<String?> show(BuildContext context, {String? locationName}) {
    return showViajaDialog<String>(
      context: context,
      barrierColor: AppColors.black.withValues(alpha: 0.75),
      builder: (ctx) => EventManualCodeDialog(locationName: locationName),
    );
  }

  @override
  State<EventManualCodeDialog> createState() => _EventManualCodeDialogState();
}

class _EventManualCodeDialogState extends State<EventManualCodeDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  static const int minCodeLength = 5;
  static const int maxCodeLength = 12;

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      final sanitized = text
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
          .toUpperCase();
      final truncated = sanitized.length > maxCodeLength
          ? sanitized.substring(0, maxCodeLength)
          : sanitized;
      if (truncated.isNotEmpty) {
        setState(() {
          _controller.text = truncated;
          _controller.selection = TextSelection.collapsed(
            offset: truncated.length,
          );
        });
      }
    }
  }

  void _handleSubmit() {
    final code = _controller.text.trim().toUpperCase();
    if (code.length >= minCodeLength && code.length <= maxCodeLength) {
      AppNav.pop(context, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final isComplete =
        code.length >= minCodeLength && code.length <= maxCodeLength;

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: ResponsiveLayout.dialogConstraints(context, maxWidth: 460),
        child: AnimatedPadding(
          padding: MediaQuery.viewInsetsOf(context),
          duration: const Duration(milliseconds: 150),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.eventSurfaceDark,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppColors.eventCardBorder,
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowMedium,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    child: InkWell(
                      onTap: () => AppNav.pop(context),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite.withValues(alpha: 0.15),
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: AppColors.cardWhite,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 6),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.dialpad_rounded,
                          color: AppColors.brandBlue,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Input Kode Manual',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Masukkan kode fisik ($minCodeLength–$maxCodeLength karakter) dari stiker pos lokasi jika kamera terhalang kabut.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextLight,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Kode Pos Event',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.slateTextLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${code.length} karakter ($minCodeLength–$maxCodeLength)',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.infoCyan,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: true,
                        maxLength: maxCodeLength,
                        textAlign: TextAlign.center,
                        textCapitalization: TextCapitalization.characters,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                          color: AppColors.cardWhite,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.cardWhite.withValues(
                            alpha: 0.08,
                          ),
                          hintText: 'Masukkan kode pos',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            letterSpacing: 0,
                            color: AppColors.slateTextMuted,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.cardWhite.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.infoCyan,
                              width: 1.5,
                            ),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          ),
                        ],
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _handleSubmit(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Contoh: KODE01',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _handlePaste,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.content_paste_rounded,
                                    color: AppColors.infoCyan,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Tempel Kode',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.infoCyan,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isComplete ? _handleSubmit : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandBlue,
                            disabledBackgroundColor: AppColors.brandBlue
                                .withValues(alpha: 0.35),
                            foregroundColor: AppColors.cardWhite,
                            disabledForegroundColor: AppColors.cardWhite
                                .withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Verifikasi Kode',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => AppNav.pop(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.arrow_back_rounded,
                              size: 14,
                              color: AppColors.cardWhite,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Kembali ke Kamera Scanner',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.cardWhite,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
          ),
        ),
      ),
    );
  }
}
