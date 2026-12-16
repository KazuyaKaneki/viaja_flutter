import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';

class ProfilePathImage extends StatelessWidget {
  final String path;
  final Widget fallback;

  const ProfilePathImage({
    super.key,
    required this.path,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return AppPathImage(path: path, fallback: fallback);
  }
}

class ProfileExplorerIdCard extends StatelessWidget {
  final String name;
  final String username;
  final String levelTitle;
  final String domicile;
  final String bio;
  final String avatarPath;
  final String coverPath;
  final VoidCallback? onLevelTap;
  final VoidCallback? onCoverEdit;
  final VoidCallback? onAvatarEdit;
  final Widget? footer;
  final bool? animateMrz;

  const ProfileExplorerIdCard({
    super.key,
    required this.name,
    required this.username,
    required this.levelTitle,
    required this.avatarPath,
    required this.coverPath,
    this.domicile = '',
    this.bio = '',
    this.onLevelTap,
    this.onCoverEdit,
    this.onAvatarEdit,
    this.footer,
    this.animateMrz,
  });

  factory ProfileExplorerIdCard.fromProfile(
    UserProfile profile, {
    Key? key,
    VoidCallback? onLevelTap,
    VoidCallback? onCoverEdit,
    VoidCallback? onAvatarEdit,
  }) {
    return ProfileExplorerIdCard(
      key: key,
      name: profile.name,
      username: profile.username,
      levelTitle: profile.levelTitle,
      domicile: profile.domicile,
      bio: profile.bio,
      avatarPath: profile.avatarPath,
      coverPath: profile.coverPath,
      onLevelTap: onLevelTap,
      onCoverEdit: onCoverEdit,
      onAvatarEdit: onAvatarEdit,
    );
  }

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return '$first$second'.toUpperCase();
  }

  String get _cleanUsername =>
      username.startsWith('@') ? username.substring(1) : username;

  String get _machineLine {
    final upperName = name.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '<');
    final level = RegExp(r'\d+').firstMatch(levelTitle)?.group(0) ?? '0';
    final title = levelTitle
        .replaceFirst(RegExp(r'^Level\s+\d+\s*'), '')
        .toUpperCase()
        .replaceAll(' ', '<');
    final line = 'VIAJA<$upperName<<LV$level<$title';
    return line.padRight(34, '<');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('profile-explorer-id-card'),
      child: Stack(
        children: [
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProfilePathImage(
                  path: coverPath,
                  fallback: const ColoredBox(color: AppColors.brandBlue),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.brandBlue.withValues(alpha: 0.1),
                        AppColors.brandBlueDark.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 14,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flight_takeoff_rounded,
                        size: 16,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'PASPOR PENJELAJAH VIAJA',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onCoverEdit != null)
                  Positioned(
                    top: 6,
                    right: 12,
                    child: _CameraButton(
                      key: const ValueKey('profile-explorer-cover-edit'),
                      tooltip: 'Ganti sampul',
                      onTap: onCoverEdit!,
                      light: true,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 96, 20, 0),
            child: Container(
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.borderColor),
                boxShadow: context.isDarkMode
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.brandBlue.withValues(alpha: 0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _PassportPhoto(
                              path: avatarPath,
                              initials: _initials,
                            ),
                            if (onAvatarEdit != null)
                              Positioned(
                                right: -6,
                                bottom: -4,
                                child: _CameraButton(
                                  key: const ValueKey(
                                    'profile-explorer-avatar-edit',
                                  ),
                                  tooltip: 'Ganti foto profil',
                                  onTap: onAvatarEdit!,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _IdentityFields(
                            name: name,
                            username: _cleanUsername,
                            domicile: domicile,
                            levelTitle: levelTitle,
                            onLevelTap: onLevelTap,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.format_quote_rounded,
                            size: 18,
                            color: AppColors.brandBlueLight,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              bio,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                height: 1.45,
                                fontStyle: FontStyle.italic,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: footer,
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(21),
                      ),
                    ),
                    child: _MrzMarquee(
                      text: _machineLine,
                      animate: animateMrz,
                      style: GoogleFonts.robotoMono(
                        fontSize: 12,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  final bool light;

  const _CameraButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: light
            ? context.cardBg.withValues(alpha: 0.92)
            : AppColors.brandBlue,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.camera_alt_rounded,
              size: 18,
              color: light
                  ? (context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark)
                  : AppColors.cardWhite,
            ),
          ),
        ),
      ),
    );
  }
}

class _PassportPhoto extends StatelessWidget {
  final String path;
  final String initials;

  const _PassportPhoto({required this.path, required this.initials});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.04,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox.square(
            dimension: 88,
            child: ProfilePathImage(
              path: path,
              fallback: ColoredBox(
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                child: Center(
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdentityFields extends StatelessWidget {
  final String name;
  final String username;
  final String domicile;
  final String levelTitle;
  final VoidCallback? onLevelTap;

  const _IdentityFields({
    required this.name,
    required this.username,
    required this.domicile,
    required this.levelTitle,
    this.onLevelTap,
  });

  Widget _field(BuildContext context, String label, String value, {double size = 13}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 9,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
            color: context.textMuted,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: size,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(context, 'NAMA', name, size: 18),
        const SizedBox(height: 4),
        _field(context, 'ID', '@$username'),
        if (domicile.isNotEmpty) ...[
          const SizedBox(height: 4),
          _field(context, 'DOMISILI', domicile),
        ],
        const SizedBox(height: 8),
        Material(
          color: AppColors.brandBlue,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            key: const ValueKey('profile-explorer-level'),
            onTap: onLevelTap,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.explore_rounded,
                    size: 14,
                    color: AppColors.cardWhite,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      levelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MrzMarquee extends StatefulWidget {
  final String text;
  final TextStyle style;
  final bool? animate;

  const _MrzMarquee({
    required this.text,
    required this.style,
    this.animate,
  });

  @override
  State<_MrzMarquee> createState() => _MrzMarqueeState();
}

class _MrzMarqueeState extends State<_MrzMarquee>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _controller;
  late final Animation<double> _curved;
  double _maxScroll = 0;

  bool get _shouldAnimate {
    if (widget.animate != null) return widget.animate!;
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    return !bindingName.contains('TestWidgetsFlutterBinding');
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
    _controller.addListener(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncAnimation());
  }

  @override
  void didUpdateWidget(covariant _MrzMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.animate != widget.animate ||
        oldWidget.style != widget.style) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncAnimation());
    }
  }

  void _onTick() {
    if (!_scrollController.hasClients || _maxScroll <= 0) return;
    _scrollController.jumpTo(_maxScroll * _curved.value);
  }

  void _syncAnimation() {
    if (!mounted || !_scrollController.hasClients) return;
    final extent = _scrollController.position.maxScrollExtent;
    _maxScroll = extent > 0.5 ? extent : 0;
    if (_maxScroll <= 0 || !_shouldAnimate) {
      _controller.stop();
      if (_scrollController.offset != 0) {
        _scrollController.jumpTo(0);
      }
      return;
    }
    final durationMs = (2200 + (_maxScroll * 25).round()).clamp(2200, 8000);
    _controller.duration = Duration(milliseconds: durationMs);
    if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _syncAnimation());
        return false;
      },
      child: SizeChangedLayoutNotifier(
        child: SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Text(
            widget.text,
            key: const ValueKey('profile-explorer-mrz'),
            maxLines: 1,
            softWrap: false,
            style: widget.style,
          ),
        ),
      ),
    );
  }
}
