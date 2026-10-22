import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';

class ProfileStyleViewModel extends Notifier<ProfileStyle> {
  @override
  ProfileStyle build() => ProfileStyle.explorer;

  void setStyle(ProfileStyle style) => state = style;
}

final profileStyleProvider =
    NotifierProvider<ProfileStyleViewModel, ProfileStyle>(
      ProfileStyleViewModel.new,
    );
