import 'package:flutter/foundation.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';

@immutable
class HomeRecommendationCard {
  final DestinationItem item;
  final bool? isOpen;
  final bool isHiddenGem;
  final bool isVisited;
  final int? trendingRank;

  const HomeRecommendationCard({
    required this.item,
    this.isOpen,
    this.isHiddenGem = false,
    this.isVisited = false,
    this.trendingRank,
  });

  String get id => item.id;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeRecommendationCard &&
        other.item.id == item.id &&
        other.isOpen == isOpen &&
        other.isHiddenGem == isHiddenGem &&
        other.isVisited == isVisited &&
        other.trendingRank == trendingRank;
  }

  @override
  int get hashCode =>
      Object.hash(item.id, isOpen, isHiddenGem, isVisited, trendingRank);
}
