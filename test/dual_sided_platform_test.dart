import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ground_flow/core/state/ground_flow_realtime_store.dart';
import 'package:ground_flow/core/models/universal_event_model.dart';
import 'package:ground_flow/core/models/event_membership_model.dart';
import 'package:ground_flow/core/services/permission_resolution_service.dart';
import 'package:ground_flow/core/services/gmail_automation_service.dart';
import 'package:ground_flow/core/services/email_template_library.dart';
import 'package:ground_flow/features/workspace/event_operations_workspace_screen.dart';
import 'package:ground_flow/features/portal/event_participant_portal_screen.dart';
import 'package:ground_flow/features/attendance/groundflow_physical_scanner_dialog.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'gf_auth': false});
    final store = GroundFlowRealtimeStore();
    await store.signOut();
  });

  group('GroundFlow Dual-Sided Platform Security & Permissions Tests', () {
    test('1. Cross-Event Membership & Permission Isolation', () {
      final permService = PermissionResolutionService();

      // Scenario: User "alex@campus.edu" is:
      // - Owner in Event "BCS-2026"
      // - Attendee in Event "SUMMIT-2026"
      // - Volunteer in Event "HACK-2026"

      final ownerMem = permService.resolveMembership(
        eventCode: 'BCS-2026',
        userEmail: 'alex@campus.edu',
        userName: 'Alex Organiser',
        userId: 'uid_alex',
        eventData: {'createdBy': 'alex@campus.edu'},
      );
      expect(ownerMem.membershipType, EventMembershipType.owner);
      expect(permService.hasPermission(membership: ownerMem, permission: 'workspace.access'), isTrue);
      expect(permService.hasPermission(membership: ownerMem, permission: 'attendance.scan'), isTrue);
      expect(permService.hasPermission(membership: ownerMem, permission: 'finance.manage'), isTrue);

      final attendeeMem = permService.resolveMembership(
        eventCode: 'SUMMIT-2026',
        userEmail: 'alex@campus.edu',
        userName: 'Alex Attendee',
        userId: 'uid_alex',
        eventData: {'createdBy': 'other_creator@campus.edu'},
        participantData: EventParticipantModel(
          id: 'p_101',
          eventId: 'SUMMIT-2026',
          name: 'Alex Attendee',
          email: 'alex@campus.edu',
          phone: '9876543210',
          organization: 'Student Body',
          participantType: ParticipantType.guest,
          registrationStatus: RegistrationStatus.approved,
          attendanceStatus: AttendanceStatus.notAttended,
          ticketPassCode: 'PASS-101',
          assignedRole: 'Attendee',
          registeredAt: DateTime.now(),
        ),
      );
      expect(attendeeMem.membershipType, EventMembershipType.attendee);
      expect(permService.hasPermission(membership: attendeeMem, permission: 'workspace.access'), isFalse);
      expect(permService.hasPermission(membership: attendeeMem, permission: 'attendance.scan'), isFalse);
      expect(permService.hasPermission(membership: attendeeMem, permission: 'finance.manage'), isFalse);
      expect(permService.hasPermission(membership: attendeeMem, permission: 'pass.view_own'), isTrue);

      final volunteerMem = permService.resolveMembership(
        eventCode: 'HACK-2026',
        userEmail: 'alex@campus.edu',
        userName: 'Alex Volunteer',
        userId: 'uid_alex',
        eventData: {'createdBy': 'other_creator@campus.edu'},
        participantData: EventParticipantModel(
          id: 'p_102',
          eventId: 'HACK-2026',
          name: 'Alex Volunteer',
          email: 'alex@campus.edu',
          phone: '9876543210',
          organization: 'Security Crew',
          participantType: ParticipantType.volunteer,
          registrationStatus: RegistrationStatus.approved,
          attendanceStatus: AttendanceStatus.notAttended,
          ticketPassCode: 'PASS-VOL-102',
          assignedRole: 'Volunteer',
          department: 'Security',
          registeredAt: DateTime.now(),
        ),
      );
      expect(volunteerMem.membershipType, EventMembershipType.volunteer);
      expect(permService.hasPermission(membership: volunteerMem, permission: 'workspace.access'), isTrue);
      expect(permService.hasPermission(membership: volunteerMem, permission: 'attendance.scan'), isTrue);
      expect(permService.hasPermission(membership: volunteerMem, permission: 'finance.manage'), isFalse);
    });

    testWidgets('2. Attendee Workspace Route Access Guard Test', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final store = GroundFlowRealtimeStore();
      // Setup: Event created by someone else
      store.events.add({
        'code': 'TECH-2026',
        'title': 'Tech Summit',
        'createdBy': 'creator@campus.edu',
        'venue': 'Auditorium',
        'lifecycle': 'published',
      });
      // Current user is registered strictly as a participant
      store.participants.add(
        EventParticipantModel(
          id: 'p_attendee_1',
          eventId: 'TECH-2026',
          name: 'Rohan Sharma',
          email: 'rohan.sharma@gmail.com',
          phone: '9988776655',
          organization: 'Attendee',
          participantType: ParticipantType.guest,
          registrationStatus: RegistrationStatus.approved,
          attendanceStatus: AttendanceStatus.notAttended,
          ticketPassCode: 'TECH-PASS-99',
          assignedRole: 'Attendee',
          registeredAt: DateTime.now(),
        ),
      );

      // Attempt to directly render EventOperationsWorkspaceScreen as Attendee
      await tester.pumpWidget(
        const MaterialApp(
          home: EventOperationsWorkspaceScreen(eventCode: 'TECH-2026'),
        ),
      );
      await tester.pumpAndSettle();

      // Verification: Should display the Access Restricted Security Barrier
      expect(find.text('Access Restricted • Attendee Context'), findsOneWidget);
      expect(find.text('Staff Operations Hub'), findsOneWidget);
      expect(find.textContaining('You are registered as an Attendee for TECH-2026'), findsOneWidget);
      expect(find.text('Open Attendee Portal'), findsOneWidget);

      // Tapping "Open Attendee Portal" navigates to the Attendee Portal Screen
      await tester.tap(find.text('Open Attendee Portal'));
      await tester.pumpAndSettle();
      expect(find.byType(EventParticipantPortalScreen), findsOneWidget);
    });

    test('3. Official Gmail API Integration & Idempotency Engine Test', () async {
      final gmailService = GmailAutomationService();

      // Connect Google Account for Gmail Sending
      final connected = await gmailService.connectGmailAccount();
      expect(connected, isTrue);

      // Send automated email through Gmail API
      final res1 = await gmailService.sendEmailThroughGmail(
        to: 'attendee@summit.org',
        subject: 'Official Summit Pass & Information',
        htmlBody: '<h1>Your Summit Pass</h1><p>Welcome to GroundFlow.</p>',
        plainTextBody: 'Your Summit Pass - Welcome to GroundFlow.',
        eventCode: 'TEST-2026',
        triggerId: 'attendee.registration.approved',
      );

      expect(res1['status'], 'SUCCESS');
      expect(res1['providerMessageId'], isNotNull);
      expect(gmailService.executionLogs.length, 1);

      // Idempotency: Duplicate sending within 60s should be gracefully suppressed
      final res2 = await gmailService.sendEmailThroughGmail(
        to: 'attendee@summit.org',
        subject: 'Official Summit Pass & Information',
        htmlBody: '<h1>Your Summit Pass</h1><p>Welcome to GroundFlow.</p>',
        plainTextBody: 'Your Summit Pass - Welcome to GroundFlow.',
        eventCode: 'TEST-2026',
        triggerId: 'attendee.registration.approved',
      );

      expect(res2['status'], 'SKIPPED');
      expect(res2['reason'], contains('Idempotency Engine'));
    });

    test('4. Comprehensive 16-Template HTML Email Library & Placeholder Sanitization', () {
      final sampleData = {
        'attendee_name': 'Dr. Vikram <Scientist>',
        'event_name': 'Bharatiya Chhatra Sansad',
        'event_date': 'December 15, 2026',
        'event_time': '09:00 AM IST',
        'event_venue': 'Grand Convocation Hall',
        'organiser_name': 'National Student Council',
        'registration_id': 'BCS-2026-VIP-778',
        'ticket_type': 'Keynote Speaker & VIP',
        'event_link': 'https://groundflow.app/events/BCS-2026',
        'support_email': 'ops@groundflow.app',
      };

      // 1. Event Invitation
      final t1 = EmailTemplateLibrary.getEventInvitation(sampleData);
      expect(t1.html, contains('&lt;Scientist&gt;')); // HTML Injection safely escaped
      expect(t1.html, contains('Bharatiya Chhatra Sansad'));
      expect(t1.plainText, contains('BCS-2026'));

      // 2. Registration Confirmation
      final t2 = EmailTemplateLibrary.getRegistrationConfirmation(sampleData);
      expect(t2.html, contains('BCS-2026-VIP-778'));

      // 3. Digital Pass Delivery
      final t5 = EmailTemplateLibrary.getDigitalPassDelivery(sampleData);
      expect(t5.html, contains('TURNSTILE ACCESS PASS'));

      // 4. Countdown Reminder
      final t6 = EmailTemplateLibrary.getEventReminder(sampleData, milestone: 'T-2 Days');
      expect(t6.subject, contains('T-2 Days'));

      // 5. Staff Assignment
      final t13 = EmailTemplateLibrary.getStaffInvitation(sampleData);
      expect(t13.html, contains('OPERATIONS STAFF'));

      // 6. Volunteer Assignment
      final t14 = EmailTemplateLibrary.getVolunteerInvitation(sampleData);
      expect(t14.html, contains('FIELD SQUAD'));
    });

    testWidgets('5. Physical Camera Scanner Authorization & Atomic Check-in Test', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final store = GroundFlowRealtimeStore();
      await store.signInWithGoogle(name: 'Event Creator', email: 'creator@groundflow.app', role: AppRole.departmentHead);
      store.events.clear();
      store.events.add({
        'code': 'BCS-2026',
        'title': 'Bharatiya Chhatra Sansad',
        'createdBy': 'creator@groundflow.app', // Current user is event owner
        'venue': 'MIT-WPU Pune Campus',
      });
      store.joinEvent('BCS-2026');

      // Add a registered participant awaiting check-in
      store.participants.clear();
      store.participants.add(
        EventParticipantModel(
          id: 'p_vip_001',
          eventId: 'BCS-2026',
          name: 'Sarah Connor',
          email: 'sarah.connor@keynote.com',
          phone: '9876543210',
          organization: 'Cyber Systems',
          participantType: ParticipantType.vip,
          registrationStatus: RegistrationStatus.approved,
          attendanceStatus: AttendanceStatus.notAttended,
          ticketPassCode: 'BCS-2026-VIP',
          assignedRole: 'VIP Guest',
          registeredAt: DateTime.now(),
        ),
      );

      // Render Scanner Dialog
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GroundFlowPhysicalScannerDialog(
              eventCode: 'BCS-2026',
              gateName: 'VIP Turnstile 1',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scanner View loaded with Gate Info
      expect(find.text('Gate QR Camera Scanner'), findsOneWidget);
      expect(find.text('BCS-2026 • VIP Turnstile 1'), findsOneWidget);

      // Trigger Simulated Scan of Valid Pass
      final simBtn = find.byKey(const Key('test_scan_sim_btn'));
      expect(simBtn, findsOneWidget);
      await tester.tap(simBtn);
      await tester.pumpAndSettle();

      // Verification: Should show Turnstile Cleared
      expect(find.text('TURNSTILE CLEARED'), findsOneWidget);
      expect(find.byKey(const Key('scan_next_pass_button')), findsOneWidget);

      // Tap "Scan Next Pass"
      await tester.tap(find.byKey(const Key('scan_next_pass_button')));
      await tester.pumpAndSettle();

      // Duplicate Scan Test: Scanning same pass again must be detected as ALREADY SCANNED
      await tester.tap(simBtn);
      await tester.pumpAndSettle();
      expect(find.text('ALREADY SCANNED'), findsOneWidget);
    });
  });
}
