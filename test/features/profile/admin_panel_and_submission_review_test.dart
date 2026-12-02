import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_destination_review_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_detail_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/admin_panel_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_content_management_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/submission_preview_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'admin sees AdminPanelSection and ContributorContentManagementSection instead of ContributorCreatorSection',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ProfileMainView(isAdmin: true)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminPanelSection), findsOneWidget);
      expect(find.byType(ContributorContentManagementSection), findsOneWidget);
      expect(find.byType(ContributorCreatorSection), findsNothing);
      expect(find.text('Pusat Admin Viaja'), findsOneWidget);
      expect(find.text('+ Destinasi'), findsOneWidget);
      expect(find.text('+ Buat Event'), findsOneWidget);
      expect(find.text('+ Misi'), findsOneWidget);
      expect(find.text('Kurasi Destinasi'), findsOneWidget);
      expect(find.text('Kurasi Event'), findsOneWidget);
      expect(find.text('Kurasi Misi'), findsOneWidget);
      expect(find.text('Destinasi Saya'), findsOneWidget);
      expect(find.text('Ajukan sebagai Kontributor'), findsNothing);
    },
  );

  testWidgets(
    'contributor sees ContributorCreatorSection and does not see AdminPanelSection',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileMainView(isContributor: true, isAdmin: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ContributorCreatorSection), findsOneWidget);
      expect(find.byType(AdminPanelSection), findsNothing);
      expect(find.text('Aksi Cepat Kontributor'), findsOneWidget);
    },
  );

  testWidgets(
    'ProfileBackButton uses 12px corner radius matching Setujui & Terbit button',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const ProfileBackButton(),
                AdminReviewBottomBar(
                  isBusy: false,
                  onReject: () {},
                  onApprove: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final backMaterial = tester.widget<Material>(
        find.descendant(
          of: find.byType(ProfileBackButton),
          matching: find.byType(Material),
        ),
      );
      expect(backMaterial.borderRadius, BorderRadius.circular(12));

      final approveBtn = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('admin-approve-button')),
      );
      final shape = approveBtn.style?.shape?.resolve({});
      expect(shape, isA<RoundedRectangleBorder>());
      expect(
        (shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(12),
      );
    },
  );

  test(
    'ContributorDestinationList preserves submissionId and merges pending update fields',
    () {
      final list = ContributorDestinationList.fromJson({
        'destinations': [
          {
            'id': 10,
            'name': 'Lawang Sewu Lama',
            'city': 'Semarang',
            'province': 'Jawa Tengah',
            'created_at': '2026-11-29T10:00:00Z',
          },
        ],
        'submissions': [
          {
            'id': 77,
            'action': 'update',
            'status': 'pending',
            'destination_id': 10,
            'payload': {
              'name': 'Lawang Sewu Revisi',
              'description': 'Deskripsi terbaru menunggu admin',
            },
            'created_at': '2026-12-01T08:00:00Z',
          },
          {
            'id': 88,
            'action': 'create',
            'status': 'pending',
            'payload': {
              'name': 'Jepang Semarang',
              'city': 'Semarang',
              'province': 'Jawa Tengah',
            },
            'created_at': '2026-12-01T09:00:00Z',
          },
        ],
      });

      final pendingUpdate = list.entries.firstWhere(
        (e) => e.destinationId == 10,
      );
      expect(pendingUpdate.status, DestinationEntryStatus.pendingChange);
      expect(pendingUpdate.submissionId, 77);
      expect(pendingUpdate.name, 'Lawang Sewu Revisi');
      expect(pendingUpdate.canEdit, isTrue);
      expect(pendingUpdate.isEditingPendingSubmission, isTrue);

      final pendingCreate = list.entries.firstWhere(
        (e) => e.submissionId == 88,
      );
      expect(pendingCreate.status, DestinationEntryStatus.pendingCreate);
      expect(pendingCreate.canEdit, isTrue);
      expect(pendingCreate.isEditingPendingSubmission, isTrue);
    },
  );

  testWidgets(
    'ContributorDestinationDetailView displays details and Edit Pengajuan / Tarik Pengajuan for pending item',
    (tester) async {
      final entry = ContributorDestinationEntry(
        submissionId: 88,
        name: 'Jepang',
        region: 'Semarang, Jawa Tengah',
        status: DestinationEntryStatus.pendingCreate,
        submittedAt: DateTime(2026, 12, 1, 9, 30),
        fields: const {
          'name': 'Jepang',
          'city': 'Semarang',
          'province': 'Jawa Tengah',
          'latitude': -7.0527,
          'longitude': 110.4354,
          'checkin_radius_m': 150,
          'xp_reward': 150,
          'description': 'Spot wisata arsitektur klasik Jepang.',
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationDetailView(initialEntry: entry),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail Pengajuan'), findsOneWidget);
      expect(find.text('Jepang'), findsOneWidget);
      expect(find.text('+150 XP'), findsOneWidget);
      expect(find.text('Radius 150 m'), findsOneWidget);
      expect(find.text('Edit Pengajuan'), findsOneWidget);
      expect(find.text('Tarik Pengajuan'), findsOneWidget);
    },
  );

  testWidgets(
    'AdminDestinationReviewView requires notes on reject and allows approve without notes',
    (tester) async {
      String? approvedWith;
      String? rejectedWith;
      final submission = AdminDestinationSubmission(
        id: 55,
        action: 'create',
        status: 'pending',
        contributorName: 'Budi Santoso',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        payload: const {
          'name': 'Jepang',
          'city': 'Semarang',
          'province': 'Jawa Tengah',
          'latitude': -7.0527,
          'longitude': 110.4354,
          'checkin_radius_m': 150,
          'xp_reward': 150,
          'description': 'Spot wisata Jepang.',
        },
      );

      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
        'session_is_logged_in': true,
        'session_access_token': 'tok-admin',
        'session_user_id': '1',
        'session_user_role': 'admin',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      Future<void> pumpReviewOnStack() async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdminDestinationReviewView(
                          submission: submission,
                          onApproveOverride: (notes) async {
                            approvedWith = notes ?? '<empty>';
                            return null;
                          },
                          onRejectOverride: (notes) async {
                            rejectedWith = notes;
                            return null;
                          },
                        ),
                      ),
                    ),
                    child: const Text('Buka'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();
      }

      await pumpReviewOnStack();

      // Tapping Tolak with empty notes blocks submission and shows inline error.
      await tester.tap(find.byKey(const ValueKey('admin-reject-button')));
      await tester.pump();
      expect(rejectedWith, isNull);
      expect(
        find.text('Catatan wajib diisi saat menolak pengajuan.'),
        findsOneWidget,
      );

      // Filling notes and tapping Tolak invokes reject override and pops back.
      await tester.enterText(
        find.byKey(const ValueKey('admin-review-notes-field')),
        'Koordinat masih kurang tepat.',
      );
      await tester.tap(find.byKey(const ValueKey('admin-reject-button')));
      await tester.pumpAndSettle();
      expect(rejectedWith, 'Koordinat masih kurang tepat.');

      // Re-open and verify Approve works with optional empty notes.
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-approve-button')));
      await tester.pumpAndSettle();
      expect(approvedWith, '<empty>');
    },
  );
}
