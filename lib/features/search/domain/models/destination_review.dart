class DestinationReview {
  /// Server id; empty for a locally added review that has not been synchronized.
  final String id;
  final String destinationId;
  final String author;
  final String avatarPath;
  final String dateLabel;
  final double rating;
  final String message;
  final List<String> photos;
  final bool isCurrentUser;
  final String authorLevel;

  const DestinationReview({
    this.id = '',
    required this.destinationId,
    required this.author,
    required this.avatarPath,
    required this.dateLabel,
    required this.rating,
    required this.message,
    this.photos = const [],
    this.isCurrentUser = false,
    this.authorLevel = 'Level 12 Wayfarer',
  });
}

class ReviewDraft {
  final String destinationId;
  final double rating;
  final String message;
  final List<String> photos;

  const ReviewDraft({
    required this.destinationId,
    this.rating = 0,
    this.message = '',
    this.photos = const [],
  });

  ReviewDraft copyWith({
    double? rating,
    String? message,
    List<String>? photos,
  }) {
    return ReviewDraft(
      destinationId: destinationId,
      rating: rating ?? this.rating,
      message: message ?? this.message,
      photos: photos ?? this.photos,
    );
  }
}
