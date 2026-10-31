import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class EventManualCodeDialog extends StatefulWidget {
  final String? locationName;

  const EventManualCodeDialog({super.key, this.locationName});

  static Future<String?> show(BuildContext context, {String? locationName}) {
    return showDialog<String>(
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

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      final sanitized = text
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
          .toUpperCase();
      final truncated = sanitized.length > 6
          ? sanitized.substring(0, 6)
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
    if (code.length == 6) {
      Navigator.of(context).pop(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final isComplete = code.length == 6;

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: AnimatedPadding(
        padding: MediaQuery.viewInsetsOf(context),
        duration: const Duration(milliseconds: 150),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.eventSurfaceDark,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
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
                    onTap: () => Navigator.of(context).pop(),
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
                      'Masukkan 6 digit kode fisik dari stiker pos lokasi jika kamera terhalang kabut.',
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
                            'Kode 6 Digit',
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
                          '${code.length}/6 Terisi',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.infoCyan,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _focusNode.requestFocus(),
                        child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cellSize = ((constraints.maxWidth - 30) / 6)
                              .clamp(32.0, 44.0);

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              final hasChar = index < code.length;
                              final isCurrent = index == code.length;

                              return Container(
                                width: cellSize,
                                height: cellSize,
                                decoration: BoxDecoration(
                                  color: hasChar
                                      ? AppColors.cardWhite.withValues(
                                          alpha: 0.15,
                                        )
                                      : (isCurrent
                                            ? AppColors.cardWhite.withValues(
                                                alpha: 0.08,
                                              )
                                            : AppColors.cardWhite.withValues(
                                                alpha: 0.04,
                                              )),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: hasChar || isCurrent
                                        ? AppColors.infoCyan
                                        : AppColors.cardWhite.withValues(
                                            alpha: 0.15,
                                          ),
                                    width: isCurrent ? 2 : 1.2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: hasChar
                                    ? FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          code[index],
                                          style: GoogleFonts.poppins(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.cardWhite,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: isCurrent
                                              ? AppColors.infoCyan
                                              : AppColors.slateTextMuted,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                              );
                            }),
                          );
                        },
                      ),
                    ),
                  ),
                    Opacity(
                      opacity: 0.0,
                      child: SizedBox(
                        height: 0,
                        width: 0,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          autofocus: true,
                          maxLength: 6,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[a-zA-Z0-9]'),
                            ),
                          ],
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _handleSubmit(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Contoh: PULANG',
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
                      onPressed: () => Navigator.of(context).pop(),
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
    );
  }
}
