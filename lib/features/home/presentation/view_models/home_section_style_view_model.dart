import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/home_section_style.dart';

class HomeSectionStyleViewModel extends Notifier<HomeSectionStyle> {
  @override
  HomeSectionStyle build() => HomeSectionStyle.playful;

  void setStyle(HomeSectionStyle style) => state = style;
}

final homeSectionStyleProvider =
    NotifierProvider<HomeSectionStyleViewModel, HomeSectionStyle>(
      HomeSectionStyleViewModel.new,
    );
