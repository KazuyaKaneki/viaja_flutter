import 'package:flutter/material.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';

/// Profile of a contributor or admin. It is the same screen every account
/// sees, with the creator tools added.
class ContributorProfileView extends StatelessWidget {
  final bool enableInteractiveDetails;

  const ContributorProfileView({
    super.key,
    this.enableInteractiveDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileMainView(
      enableInteractiveDetails: enableInteractiveDetails,
      isContributor: true,
    );
  }
}
