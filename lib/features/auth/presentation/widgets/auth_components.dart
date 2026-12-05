import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class AuthSkyScaffold extends StatelessWidget {
  final List<Widget> children;

  const AuthSkyScaffold({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveLayout.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.authSkyGradient),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (screenType == ScreenType.desktop && children.length >= 2) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ResponsiveCenter(
                        maxWidth: 1080,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 28,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  children.first,
                                  const SizedBox(height: 24),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: _AuthDesktopHighlights(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 40),
                            SizedBox(
                              width: 500,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: children.sublist(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              );

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const ClampingScrollPhysics(),
                child: screenType == ScreenType.tablet
                    ? ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: ResponsiveCenter(
                          maxWidth: 540,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: content,
                        ),
                      )
                    : content,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AuthDesktopHighlights extends StatelessWidget {
  const _AuthDesktopHighlights();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: const [
          _DesktopHighlightRow(
            icon: Icons.explore_outlined,
            title: 'Peta & Misi GPS Nusantara',
            subtitle: 'Check-in di destinasi nyata dan kumpulkan XP.',
          ),
          SizedBox(height: 14),
          _DesktopHighlightRow(
            icon: Icons.verified_user_outlined,
            title: 'Paspor & Lencana Penjelajah',
            subtitle: 'Catat rekam jejak perjalanan dan raih lencana eksklusif.',
          ),
          SizedBox(height: 14),
          _DesktopHighlightRow(
            icon: Icons.photo_camera_outlined,
            title: 'Cerita & Ulasan Terkurasi',
            subtitle: 'Bagikan spot tersembunyi untuk sesama petualang.',
          ),
        ],
      ),
    );
  }
}

class _DesktopHighlightRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DesktopHighlightRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: AppColors.coastalSkyLight,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AuthFloatingCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  const AuthFloatingCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.margin = const EdgeInsets.fromLTRB(20, 18, 20, 28),
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 22),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.coastalSkyBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.coastalSkyDeep.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthSegmentedTabs extends StatelessWidget {
  final bool isLoginActive;
  final VoidCallback onSelectLogin;
  final VoidCallback onSelectRegister;
  final double height;
  final double borderRadius;
  final double fontSize;

  const AuthSegmentedTabs({
    super.key,
    required this.isLoginActive,
    required this.onSelectLogin,
    required this.onSelectRegister,
    this.height = 46,
    this.borderRadius = 14,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.coastalSkySoft,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.coastalSkyBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Masuk',
              selected: isLoginActive,
              radius: borderRadius - 3,
              fontSize: fontSize,
              onTap: onSelectLogin,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentTab(
              label: 'Daftar',
              selected: !isLoginActive,
              radius: borderRadius - 3,
              fontSize: fontSize,
              onTap: onSelectRegister,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final double radius;
  final double fontSize;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.radius,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.coastalSkyDeep : AppColors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.coastalNavy,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool isLoading;
  final double height;
  final double borderRadius;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 52,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.coastalSkyDeep.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.coastalSkyDeep,
          disabledBackgroundColor: AppColors.coastalSkyDeep.withValues(
            alpha: 0.7,
          ),
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 18, color: AppColors.white),
                  ],
                ],
              ),
      ),
    );
  }
}

class AuthPerforatedDivider extends StatelessWidget {
  const AuthPerforatedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 10.0;
          const dashGap = 6.0;
          final count =
              ((constraints.maxWidth + dashGap) / (dashWidth + dashGap))
                  .floor()
                  .clamp(6, 40);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => Container(
                width: dashWidth,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.slateBorderLight,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class AuthOtpRow extends StatefulWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool hasError;
  final VoidCallback onOtpChanged;
  final void Function(int startIndex, String value) onDistribute;

  const AuthOtpRow({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.hasError,
    required this.onOtpChanged,
    required this.onDistribute,
  });

  @override
  State<AuthOtpRow> createState() => _AuthOtpRowState();
}

class _AuthOtpRowState extends State<AuthOtpRow> {
  void _handleNodeChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final f in widget.focusNodes) {
      f.addListener(_handleNodeChange);
    }
  }

  @override
  void didUpdateWidget(covariant AuthOtpRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNodes != widget.focusNodes) {
      for (final f in oldWidget.focusNodes) {
        f.removeListener(_handleNodeChange);
      }
      for (final f in widget.focusNodes) {
        f.addListener(_handleNodeChange);
      }
    }
  }

  @override
  void dispose() {
    for (final f in widget.focusNodes) {
      f.removeListener(_handleNodeChange);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final length = widget.controllers.length;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Row(
        children: List.generate(length, (index) {
          final isFocused = widget.focusNodes[index].hasFocus;
          final isFilled = widget.controllers[index].text.isNotEmpty;

          final Color fillColor;
          final Color borderColor;
          final double borderWidth;

          if (widget.hasError) {
            fillColor = AppColors.cardWhite;
            borderColor = AppColors.badgeRed;
            borderWidth = 1.5;
          } else if (isFocused) {
            fillColor = AppColors.cardWhite;
            borderColor = AppColors.coastalSkyDeep;
            borderWidth = 2;
          } else if (isFilled) {
            fillColor = AppColors.coastalSkySoft;
            borderColor = AppColors.primaryBlue;
            borderWidth = 1.5;
          } else {
            fillColor = AppColors.pageBackgroundAlt;
            borderColor = AppColors.slateBorderLight;
            borderWidth = 1;
          }

          return Expanded(
            child: Container(
              height: 54,
              margin: EdgeInsets.only(left: index == 0 ? 0 : 4, right: index == length - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Center(
                child: Focus(
                  skipTraversal: true,
                  onKeyEvent: (_, event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.backspace &&
                        widget.controllers[index].text.isEmpty &&
                        index > 0) {
                      widget.controllers[index - 1].clear();
                      widget.focusNodes[index - 1].requestFocus();
                      setState(() {});
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: TextField(
                    controller: widget.controllers[index],
                    focusNode: widget.focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) {
                      widget.onOtpChanged();
                      if (val.length > 1) {
                        if (index == length - 1) {
                          widget.controllers[index].text = val.substring(
                            val.length - 1,
                          );
                          widget.controllers[index].selection =
                              const TextSelection.collapsed(offset: 1);
                          setState(() {});
                          return;
                        }
                        widget.onDistribute(index, val);
                        setState(() {});
                        return;
                      }
                      if (val.isNotEmpty && index < length - 1) {
                        widget.focusNodes[index + 1].requestFocus();
                      } else if (val.isEmpty && index > 0) {
                        widget.focusNodes[index - 1].requestFocus();
                      }
                      setState(() {});
                    },
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class AuthPasswordStrengthCard extends StatelessWidget {
  final String password;
  final String strengthLabel;

  const AuthPasswordStrengthCard({
    super.key,
    required this.password,
    required this.strengthLabel,
  });

  @override
  Widget build(BuildContext context) {
    final int activeBars;
    final Color activeColor;
    final Color pillBg;
    final Color pillBorder;
    final Color pillText;

    if (password.isEmpty) {
      activeBars = 0;
      activeColor = AppColors.slateBorderLight;
      pillBg = AppColors.errorRedPastel;
      pillBorder = AppColors.badgeRed.withValues(alpha: 0.35);
      pillText = AppColors.errorRedText;
    } else if (strengthLabel == 'Kuat') {
      final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(password);
      activeBars = (password.length >= 12 || (password.length >= 10 && hasSymbol))
          ? 4
          : 3;
      activeColor = AppColors.successGreen;
      pillBg = AppColors.statMintPastel;
      pillBorder = AppColors.journeyMintLight;
      pillText = AppColors.statMintText;
    } else if (strengthLabel == 'Sedang') {
      activeBars = 2;
      activeColor = AppColors.streakOrange;
      pillBg = AppColors.streakOrangePastel;
      pillBorder = AppColors.streakFlameLight;
      pillText = AppColors.statPeachText;
    } else {
      activeBars = 1;
      activeColor = AppColors.badgeRed;
      pillBg = AppColors.errorRedPastel;
      pillBorder = AppColors.badgeRed.withValues(alpha: 0.35);
      pillText = AppColors.errorRedText;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kekuatan Sandi',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.streakBodyText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: pillBorder),
                ),
                child: Text(
                  strengthLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: pillText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: i < activeBars
                          ? activeColor
                          : AppColors.slateBorderLight,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Min. 8 karakter · Kombinasi huruf besar & angka',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.streakBodyText,
            ),
          ),
        ],
      ),
    );
  }
}

class AuthInfoCallout extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;

  const AuthInfoCallout({
    super.key,
    required this.text,
    this.icon = Icons.explore_outlined,
    this.backgroundColor = AppColors.coastalSkySoft,
    this.borderColor = AppColors.coastalSkyBorder,
    this.textColor = AppColors.coastalNavy,
    this.borderRadius = 13,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w500,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.coastalSkyDeep),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: fontWeight,
                color: textColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
