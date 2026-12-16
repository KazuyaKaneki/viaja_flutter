import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';

final RegExp mentionHighlightPattern = RegExp(r'@[A-Za-z0-9_.]{2,50}');
final RegExp _activeMentionPattern = RegExp(r'(?:^|\s)@([A-Za-z0-9_.]{0,50})$');

class MentionTextEditingController extends TextEditingController {
  MentionTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final children = <InlineSpan>[];
    var offset = 0;
    for (final match in mentionHighlightPattern.allMatches(text)) {
      if (match.start > offset) {
        children.add(TextSpan(text: text.substring(offset, match.start)));
      }
      children.add(
        TextSpan(
          text: match.group(0),
          style: (style ?? const TextStyle()).copyWith(
            color: context.brandColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      offset = match.end;
    }
    if (offset < text.length) {
      children.add(TextSpan(text: text.substring(offset)));
    }
    return TextSpan(style: style, children: children);
  }
}

class MentionRichText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const MentionRichText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var offset = 0;
    for (final match in mentionHighlightPattern.allMatches(text)) {
      if (match.start > offset) {
        spans.add(TextSpan(text: text.substring(offset, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            color: context.brandColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      offset = match.end;
    }
    if (offset < text.length) {
      spans.add(TextSpan(text: text.substring(offset)));
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}

class MentionSuggestionStrip extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;

  const MentionSuggestionStrip({
    super.key,
    required this.controller,
    this.focusNode,
  });

  @override
  ConsumerState<MentionSuggestionStrip> createState() =>
      _MentionSuggestionStripState();
}

class _MentionSuggestionStripState
    extends ConsumerState<MentionSuggestionStrip> {
  Timer? _debounce;
  String? _activeQuery;
  int _tokenStart = -1;
  List<FeedTraveler> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant MentionSuggestionStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final value = widget.controller.value;
    final cursor = value.selection.baseOffset;
    if (cursor < 0 || cursor > value.text.length) {
      _clearSuggestions();
      return;
    }

    final beforeCursor = value.text.substring(0, cursor);
    final match = _activeMentionPattern.firstMatch(beforeCursor);
    if (match == null) {
      _clearSuggestions();
      return;
    }

    final query = match.group(1) ?? '';
    final atOffset = beforeCursor.lastIndexOf('@');
    if (atOffset < 0) {
      _clearSuggestions();
      return;
    }

    _activeQuery = query;
    _tokenStart = atOffset;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), () {
      _loadSuggestions(query);
    });
  }

  void _clearSuggestions() {
    if (_activeQuery == null && _suggestions.isEmpty) return;
    _debounce?.cancel();
    if (!mounted) return;
    setState(() {
      _activeQuery = null;
      _tokenStart = -1;
      _suggestions = const [];
    });
  }

  Future<void> _loadSuggestions(String query) async {
    final results = await ref
        .read(feedsViewModelProvider.notifier)
        .searchMentionUsers(query);
    if (!mounted || _activeQuery != query) return;
    setState(() {
      _suggestions = results;
    });
  }

  void _insertMention(FeedTraveler traveler) {
    final value = widget.controller.value;
    final cursor = value.selection.baseOffset;
    if (_tokenStart < 0 || cursor < _tokenStart || cursor > value.text.length) {
      return;
    }
    final cleanHandle = traveler.handle.replaceFirst(RegExp(r'^@+'), '');
    final inserted = '@$cleanHandle ';
    final updatedText = value.text.replaceRange(_tokenStart, cursor, inserted);
    final nextCursor = _tokenStart + inserted.length;
    widget.controller.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
    _clearSuggestions();
    widget.focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (_activeQuery == null || _suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      constraints: const BoxConstraints(maxHeight: 156),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: context.borderColor),
        itemBuilder: (context, index) {
          final traveler = _suggestions[index];
          final handleText = traveler.handle.startsWith('@')
              ? traveler.handle
              : '@${traveler.handle}';
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _insertMention(traveler),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    FeedAvatar(
                      imagePath: traveler.avatarPath,
                      size: 28,
                      showStoryRing: false,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            traveler.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            handleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.brandColor,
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
        },
      ),
    );
  }
}
