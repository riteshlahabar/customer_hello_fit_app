import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/hf_date.dart';
import '../addresses_screen.dart';
import '../data/profile_models.dart';
import '../edit_profile_screen.dart';
import '../profile_providers.dart';
import 'profile_info_card.dart';

/// Page 40's "Personal Information" card.
///
/// **The Account section is gone and the address lives here** (client,
/// 27-11-2026): Saved Trainers moved to the sidebar, and My Addresses is now
/// a row in this card beside the mobile, the email and the date of birth —
/// which is where a customer looks for it.
///
/// Every row that leads somewhere now leads to a real screen: the address row
/// to page 42, and email and date of birth to page 41. The two stand-ins this
/// card used to push are deleted.
///
/// **The mobile row does not lead anywhere.** It is the login identity; the
/// API changes it only by verifying a new number and there is no route for
/// that, so the row carries no chevron rather than a chevron that cannot
/// deliver. §3.2's `PATCH` deliberately omits `mobile`.
///
/// **The date of birth is `dd-mm-yyyy`** (hard rule 4), overriding the
/// design's "15 August 1998".
class ProfilePersonalInfo extends ConsumerWidget {
  const ProfilePersonalInfo({super.key, required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The same feed page 09's and page 10's location rows read, so all three
    // name the default address identically.
    final location = ref.watch(defaultLocationLabelProvider).value;
    final dob = profile.dob;

    void edit() => EditProfileScreen.push(context, profile);

    return ProfileInfoCard(
      heading: 'Personal Information',
      rows: [
        ProfileInfoRow(
          icon: Icons.call_outlined,
          subtitle: 'Mobile Number',
          title: profile.mobile,
        ),
        ProfileInfoRow(
          icon: Icons.mail_outline,
          subtitle: 'Email Address',
          title: profile.email?.isNotEmpty == true
              ? profile.email!
              : 'Add an email address',
          onTap: edit,
        ),
        ProfileInfoRow(
          icon: Icons.cake_outlined,
          subtitle: 'Date of Birth',
          title: dob == null ? 'Not added' : HfDate.format(dob),
          onTap: edit,
        ),
        ProfileInfoRow(
          icon: Icons.place_outlined,
          subtitle: 'My Addresses',
          // "Area, City" when the pincode maps to a service area. The label
          // is null with no saved address, or with one whose pincode is not
          // covered yet — the row then invites the address rather than
          // inventing a city.
          title: location ?? 'Add an address',
          last: true,
          onTap: () => AddressesScreen.push(context),
        ),
      ],
    );
  }
}
