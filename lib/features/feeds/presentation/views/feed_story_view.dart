import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';

class FeedStoryView extends ConsumerStatefulWidget {
  final int initialIndex;

  const FeedStoryView({this.initialIndex = 0, super.key});

  @override
  ConsumerState<FeedStoryView> createState() => _FeedStoryViewState();
}

class _FeedStoryViewState extends ConsumerState<FeedStoryView>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late int _currentUserIndex;
  int _currentSlideIndex = 0;
  final TextEditingController _replyController = TextEditingController();

  static const _slideDuration = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _currentUserIndex = widget.initialIndex;
    _currentSlideIndex = 0;
    _progressController = AnimationController(
      vsync: this,
      duration: _slideDuration,
    )
      ..addStatusListener(_onProgressStatus)
      ..forward();
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_onProgressStatus);
    _progressController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      final stories =
          ref.read(feedsViewModelProvider.select((s) => s.stories));
      _nextSlide(stories);
    }
  }

  void _goToUser(int userIndex, List<FeedStory> stories) {
    if (userIndex < 0 || userIndex >= stories.length) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _currentUserIndex = userIndex;
      _currentSlideIndex = 0;
    });
    _progressController
      ..reset()
      ..forward();
  }

  void _nextSlide(List<FeedStory> stories) {
    if (stories.isEmpty) return;
    final story = stories[_currentUserIndex];
    if (_currentSlideIndex < story.slideCount - 1) {
      setState(() => _currentSlideIndex++);
      _progressController
        ..reset()
        ..forward();
    } else {
      _goToUser(_currentUserIndex + 1, stories);
    }
  }

  void _previousSlide(List<FeedStory> stories) {
    if (stories.isEmpty) return;
    if (_currentSlideIndex > 0) {
      setState(() => _currentSlideIndex--);
      _progressController
        ..reset()
        ..forward();
    } else {
      if (_currentUserIndex > 0) {
        _goToUser(_currentUserIndex - 1, stories);
      } else {
        Navigator.of(context).maybePop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(
      feedsViewModelProvider.select((state) => state.stories),
    );

    if (stories.isEmpty) {
      return const Scaffold(backgroundColor: AppColors.black);
    }

    final safeIndex = _currentUserIndex.clamp(0, stories.length - 1);
    final story = stories[safeIndex];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.black,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          onTapUp: (details) {
            final width = MediaQuery.sizeOf(context).width;
            if (details.globalPosition.dx < width / 3) {
              _previousSlide(stories);
            } else {
              _nextSlide(stories);
            }
          },
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0.0;
            if (velocity < -200) {
              _goToUser(_currentUserIndex + 1, stories);
            } else if (velocity > 200) {
              _goToUser(_currentUserIndex - 1, stories);
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Image.asset(
                  story.imagePath,
                  key: ValueKey('${story.id}_$_currentSlideIndex'),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.brandBlueDark,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.landscape_rounded,
                      color: AppColors.cardWhite,
                      size: 64,
                    ),
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.black,
                      AppColors.transparent,
                      AppColors.black,
                    ],
                    stops: [0.0, 0.35, 1.0],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Column(
                        children: [
                          _ProgressBarRow(
                            slideCount: story.slideCount,
                            currentSlideIndex: _currentSlideIndex,
                            progressController: _progressController,
                            onTapSlide: (i) {
                              setState(() => _currentSlideIndex = i);
                              _progressController
                                ..reset()
                                ..forward();
                            },
                          ),
                          const SizedBox(height: 10),
                          _StoryHeader(
                            story: story,
                            onClose: () => Navigator.of(context).maybePop(),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _StoryCaption(story: story),
                    _StoryReplyBar(
                      story: story,
                      replyController: _replyController,
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressBarRow extends StatelessWidget {
  final int slideCount;
  final int currentSlideIndex;
  final AnimationController progressController;
  final ValueChanged<int> onTapSlide;

  const _ProgressBarRow({
    required this.slideCount,
    required this.currentSlideIndex,
    required this.progressController,
    required this.onTapSlide,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(slideCount, (i) {
        return Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTapSlide(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 2.5,
                  child: i < currentSlideIndex
                      ? const ColoredBox(color: AppColors.cardWhite)
                      : i == currentSlideIndex
                          ? AnimatedBuilder(
                              animation: progressController,
                              builder: (context, child) {
                                return LinearProgressIndicator(
                                  value: progressController.value,
                                  backgroundColor:
                                      AppColors.cardWhite.withValues(alpha: 0.35),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.cardWhite,
                                  ),
                                  minHeight: 2.5,
                                );
                              },
                            )
                          : ColoredBox(
                              color: AppColors.cardWhite.withValues(alpha: 0.35),
                            ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StoryHeader extends StatelessWidget {
  final FeedStory story;
  final VoidCallback onClose;

  const _StoryHeader({required this.story, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FeedAvatar(imagePath: story.avatarPath, size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      story.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                  if (story.level.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBlue,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        story.level,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Text(
                    story.timeAgo,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.cardWhite.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              if (story.handle.isNotEmpty)
                Text(
                  story.handle,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.cardWhite.withValues(alpha: 0.75),
                  ),
                ),
              if (story.location.isNotEmpty)
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 11,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        story.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.cardWhite.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        IconButton(
          onPressed: onClose,
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.cardWhite,
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _StoryCaption extends StatelessWidget {
  final FeedStory story;

  const _StoryCaption({required this.story});

  @override
  Widget build(BuildContext context) {
    if (story.caption.isEmpty) return const SizedBox.shrink();

    final hashtagPattern = RegExp(r'#\w+');
    final spans = <TextSpan>[];
    var offset = 0;
    for (final match in hashtagPattern.allMatches(story.caption)) {
      if (match.start > offset) {
        spans.add(TextSpan(text: story.caption.substring(offset, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: const TextStyle(
            color: AppColors.infoCyan,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      offset = match.end;
    }
    if (offset < story.caption.length) {
      spans.add(TextSpan(text: story.caption.substring(offset)));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Text.rich(
        TextSpan(children: spans),
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.cardWhite,
          height: 1.4,
        ),
      ),
    );
  }
}

class _StoryReplyBar extends StatelessWidget {
  final FeedStory story;
  final TextEditingController replyController;

  const _StoryReplyBar({
    required this.story,
    required this.replyController,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = story.name.isEmpty
        ? 'Kirim pesan...'
        : 'Kirim pesan ke ${story.name}...';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.cardWhite.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.centerLeft,
              child: TextField(
                controller: replyController,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.cardWhite,
                ),
                decoration: InputDecoration(
                  hintText: placeholder,
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.cardWhite.withValues(alpha: 0.6),
                  ),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _CircleStoryButton(
            onPressed: () {},
            child: const Icon(
              Icons.approval_outlined,
              color: AppColors.cardWhite,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
          _CircleStoryButton(
            onPressed: () {
              if (replyController.text.trim().isNotEmpty) {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(context).pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Balasan cerita terkirim')),
                );
              }
            },
            child: const Icon(
              Icons.send_rounded,
              color: AppColors.cardWhite,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleStoryButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _CircleStoryButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardWhite.withValues(alpha: 0.15),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: child),
        ),
      ),
    );
  }
}
