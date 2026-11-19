import 'gmail_automation_service.dart';

/// Bundle containing both Rich HTML and Clean Plain-Text email variants
class FormattedEmailContent {
  final String subject;
  final String html;
  final String plainText;

  const FormattedEmailContent({
    required this.subject,
    required this.html,
    required this.plainText,
  });
}

/// Official GroundFlow Cyber-Glassmorphism & Enterprise HTML Email Templates
class EmailTemplateLibrary {
  // Base CSS styles for universal client compatibility
  static const String _baseStyles = '''
    body, p, h1, h2, h3, h4, table, td { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; }
    body { margin: 0; padding: 0; background-color: #0A0A0E; color: #FFFFFF; -webkit-text-size-adjust: 100%; -ms-text-size-adjust: 100%; }
    table { border-spacing: 0; border-collapse: collapse; mso-table-lspace: 0pt; mso-table-rspace: 0pt; }
    td { padding: 0; }
    img { -ms-interpolation-mode: bicubic; }
    .card { background-color: #121216; border: 1px solid #27272A; border-radius: 14px; }
  ''';

  /// Wrap body content into the complete responsive email container
  static String _wrapContainer({
    required String title,
    required String badgeText,
    required String badgeColor,
    required String bodyHtml,
    required String footerText,
  }) {
    return '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$title</title>
  <style type="text/css">
    $_baseStyles
  </style>
</head>
<body style="margin:0;padding:24px 12px;background-color:#0A0A0E;color:#FFFFFF;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:620px;margin:0 auto;">
    <!-- HEADER -->
    <tr>
      <td style="padding:16px 20px 24px;text-align:left;">
        <table width="100%" cellpadding="0" cellspacing="0">
          <tr>
            <td align="left" style="vertical-align:middle;">
              <span style="display:inline-block;background-color:#FFFFFF;color:#000000;font-weight:900;font-size:16px;padding:6px 10px;border-radius:8px;letter-spacing:-0.5px;">GF</span>
              <span style="color:#FFFFFF;font-size:18px;font-weight:800;letter-spacing:-0.3px;margin-left:8px;vertical-align:middle;">GroundFlow</span>
            </td>
            <td align="right" style="vertical-align:middle;">
              <span style="display:inline-block;background-color:${badgeColor}22;color:$badgeColor;border:1px solid ${badgeColor}55;font-size:11px;font-weight:700;padding:4px 10px;border-radius:20px;letter-spacing:0.3px;">
                $badgeText
              </span>
            </td>
          </tr>
        </table>
      </td>
    </tr>

    <!-- MAIN BODY CARD -->
    <tr>
      <td class="card" style="background-color:#121216;border:1px solid #27272A;border-radius:16px;padding:28px 24px;">
        $bodyHtml
      </td>
    </tr>

    <!-- FOOTER -->
    <tr>
      <td style="padding:24px 20px 12px;text-align:center;color:#71717A;font-size:12px;line-height:1.5;">
        <p style="margin:0 0 6px;">$footerText</p>
        <p style="margin:0;font-size:11px;color:#52525B;">Powered by GroundFlow Native Gmail Engine • Encrypted Multi-Tier Logistics</p>
      </td>
    </tr>
  </table>
</body>
</html>
''';
  }

  // ===========================================================================
  // 1. EVENT INVITATION TEMPLATE
  // ===========================================================================
  static FormattedEmailContent getEventInvitation(Map<String, String> data) {
    final subject = '[GroundFlow] Exclusive VIP Invitation: {{event_name}} ({{event_date}})';
    final html = _wrapContainer(
      title: 'Event Invitation',
      badgeText: 'OFFICIAL INVITATION',
      badgeColor: '#38BDF8',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;letter-spacing:-0.4px;">You're Invited to {{event_name}}</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          You have received an exclusive invitation to attend <strong>{{event_name}}</strong>. Below are the venue and access schedule details.
        </p>

        <table width="100%" cellpadding="12" cellspacing="0" style="background-color:#18181D;border-radius:10px;border:1px solid #2E2E36;margin-bottom:24px;">
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;">DATE & TIME</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;">{{event_date}} • {{event_time}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">VENUE</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;border-top:1px solid #222228;">{{event_venue}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">ORGANIZER</td>
            <td style="color:#38BDF8;font-size:13px;font-weight:600;text-align:right;border-top:1px solid #222228;">{{organiser_name}}</td>
          </tr>
        </table>

        <div style="text-align:center;margin:28px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Confirm & Claim Your Pass</a>
        </div>
      ''',
      footerText: 'If you have questions, reach out to {{support_email}}.',
    );

    final plainText = '''
================================================================================
OFFICIAL EVENT INVITATION: {{event_name}}
================================================================================
Hello {{attendee_name}},

You have been invited to {{event_name}}.
• Date & Time: {{event_date}} at {{event_time}}
• Venue: {{event_venue}}
• Host: {{organiser_name}}

Accept your invitation and claim your digital pass:
{{event_link}}

Questions? Contact: {{support_email}}
================================================================================
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 2. REGISTRATION CONFIRMATION TEMPLATE
  // ===========================================================================
  static FormattedEmailContent getRegistrationConfirmation(Map<String, String> data) {
    final subject = '[GroundFlow] Registration Confirmed: {{event_name}} (Ref: {{registration_id}})';
    final html = _wrapContainer(
      title: 'Registration Confirmed',
      badgeText: 'REGISTRATION VERIFIED',
      badgeColor: '#10B981',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;letter-spacing:-0.4px;">Registration Confirmed!</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Welcome <strong style="color:#FFFFFF;">{{attendee_name}}</strong>! Your seat has been secured for <strong>{{event_name}}</strong>.
        </p>

        <table width="100%" cellpadding="12" cellspacing="0" style="background-color:#18181D;border-radius:10px;border:1px solid #2E2E36;margin-bottom:20px;">
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;">REGISTRATION ID</td>
            <td style="color:#10B981;font-size:13px;font-weight:700;text-align:right;">{{registration_id}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">CATEGORY</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;border-top:1px solid #222228;">{{ticket_type}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">SCHEDULE</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;border-top:1px solid #222228;">{{event_date}} • {{event_time}}</td>
          </tr>
        </table>

        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">View Pass in GroundFlow</a>
        </div>
      ''',
      footerText: 'Your digital turnstile QR pass is now active on your GroundFlow account.',
    );

    final plainText = '''
================================================================================
GROUNDFLOW REGISTRATION CONFIRMATION
================================================================================
Hello {{attendee_name}},

Your registration for {{event_name}} is confirmed!
• Registration ID: {{registration_id}}
• Category: {{ticket_type}}
• Date & Time: {{event_date}} • {{event_time}}
• Venue: {{event_venue}}

Open your GroundFlow Attendee Portal to view your digital QR pass:
{{event_link}}
================================================================================
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 3. REGISTRATION APPROVAL TEMPLATE
  // ===========================================================================
  static FormattedEmailContent getRegistrationApproval(Map<String, String> data) {
    final subject = '[GroundFlow] Clearance Approved: Your pass for {{event_name}} is Ready';
    final html = _wrapContainer(
      title: 'Registration Approved',
      badgeText: 'SECURITY CLEARED',
      badgeColor: '#10B981',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Application Approved</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          The organizing committee has reviewed and officially approved your registration for <strong>{{event_name}}</strong>.
        </p>

        <div style="background-color:#0D1712;border:1px solid #10B98155;border-radius:10px;padding:16px;text-align:center;margin-bottom:20px;">
          <p style="color:#10B981;font-size:12px;font-weight:800;margin:0 0 4px;letter-spacing:1px;">ENTRY CODE PASS</p>
          <p style="color:#FFFFFF;font-size:20px;font-weight:900;letter-spacing:2px;margin:0;">{{registration_id}}</p>
        </div>

        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Access Your Digital Badge</a>
        </div>
      ''',
      footerText: 'Please have this pass ready upon arrival at gate turnstiles.',
    );

    final plainText = '''
================================================================================
GROUNDFLOW REGISTRATION APPROVAL
================================================================================
Hello {{attendee_name}},

Your registration for {{event_name}} has been approved.
Pass Token: {{registration_id}}
Venue: {{event_venue}}
Date: {{event_date}} • {{event_time}}

Access your badge: {{event_link}}
================================================================================
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 4. REGISTRATION REJECTION / CAPACITY NOTICE
  // ===========================================================================
  static FormattedEmailContent getRegistrationRejection(Map<String, String> data) {
    final subject = '[GroundFlow] Update Regarding Your Registration for {{event_name}}';
    final html = _wrapContainer(
      title: 'Registration Notice',
      badgeText: 'STATUS UPDATE',
      badgeColor: '#F43F5E',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Registration Update</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          Thank you for your interest in <strong>{{event_name}}</strong>. Due to venue capacity restrictions and department quotas, we are unable to confirm your seat at this time.
        </p>

        <p style="color:#A1A1AA;font-size:13px;line-height:1.5;">
          If additional seats or virtual sessions become available, you will be notified automatically.
        </p>
      ''',
      footerText: 'Contact {{support_email}} for inquiries regarding future sessions.',
    );

    final plainText = '''
Hello {{attendee_name}},

Thank you for your interest in {{event_name}}. Due to capacity limits, we cannot confirm your seat at this time.
If spots open, you will receive an automated notification.

Support: {{support_email}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 5. DIGITAL PASS DELIVERY TEMPLATE
  // ===========================================================================
  static FormattedEmailContent getDigitalPassDelivery(Map<String, String> data) {
    final subject = '[GroundFlow] Your Official Digital Gate Pass for {{event_name}}';
    final html = _wrapContainer(
      title: 'Digital Gate Pass',
      badgeText: 'TURNSTILE ACCESS PASS',
      badgeColor: '#A78BFA',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Your Gate Pass is Ready</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Attendee: <strong style="color:#FFFFFF;">{{attendee_name}}</strong> • Pass Type: <strong style="color:#A78BFA;">{{ticket_type}}</strong>
        </p>

        <table width="100%" cellpadding="16" cellspacing="0" style="background-color:#161622;border:1px solid #38384E;border-radius:12px;text-align:center;margin-bottom:24px;">
          <tr>
            <td>
              <p style="color:#A78BFA;font-size:11px;font-weight:800;letter-spacing:1.5px;margin:0 0 8px;">DIGITAL TURNSTILE TOKEN</p>
              <p style="color:#FFFFFF;font-size:24px;font-weight:900;letter-spacing:3px;margin:0 0 10px;">{{registration_id}}</p>
              <p style="color:#A1A1AA;font-size:12px;margin:0;">Scan at any GroundFlow entrance turnstile or scanner station</p>
            </td>
          </tr>
        </table>

        <div style="text-align:center;margin:20px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Open Pass in App</a>
        </div>
      ''',
      footerText: 'This pass is non-transferable and tied to {{attendee_name}}.',
    );

    final plainText = '''
================================================================================
GROUNDFLOW DIGITAL GATE PASS
================================================================================
Attendee: {{attendee_name}}
Event: {{event_name}}
Token: {{registration_id}}
Venue: {{event_venue}}
Date: {{event_date}} • {{event_time}}

Hold this token to any GroundFlow turnstile or camera scanner for rapid admission.
Open pass: {{event_link}}
================================================================================
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 6. EVENT COUNTDOWN REMINDER TEMPLATES
  // ===========================================================================
  static FormattedEmailContent getEventReminder(Map<String, String> data, {String milestone = 'T-1 Day'}) {
    final subject = '[GroundFlow Reminder] $milestone: {{event_name}} ({{event_date}})';
    final html = _wrapContainer(
      title: 'Event Reminder',
      badgeText: milestone.toUpperCase(),
      badgeColor: '#F59E0B',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">$milestone Until {{event_name}}</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          This is your scheduled operational reminder that <strong>{{event_name}}</strong> is taking place shortly!
        </p>

        <table width="100%" cellpadding="12" cellspacing="0" style="background-color:#18181D;border-radius:10px;border:1px solid #2E2E36;margin-bottom:20px;">
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;">WHEN</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;">{{event_date}} • {{event_time}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">WHERE</td>
            <td style="color:#FFFFFF;font-size:13px;font-weight:600;text-align:right;border-top:1px solid #222228;">{{event_venue}}</td>
          </tr>
          <tr>
            <td style="color:#71717A;font-size:12px;font-weight:700;border-top:1px solid #222228;">GATE PASS</td>
            <td style="color:#F59E0B;font-size:13px;font-weight:700;text-align:right;border-top:1px solid #222228;">{{registration_id}}</td>
          </tr>
        </table>

        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Open Schedule & Passes</a>
        </div>
      ''',
      footerText: 'Gate turnstiles open 30 minutes prior to session commencement.',
    );

    final plainText = '''
================================================================================
EVENT COUNTDOWN REMINDER: $milestone
================================================================================
Hello {{attendee_name}},

{{event_name}} is taking place on {{event_date}} at {{event_time}}!
Venue: {{event_venue}}
Your Digital Pass: {{registration_id}}

View in GroundFlow: {{event_link}}
================================================================================
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 7. SCHEDULE CHANGE NOTIFICATION
  // ===========================================================================
  static FormattedEmailContent getScheduleChange(Map<String, String> data) {
    final subject = '[GroundFlow Alert] Important Schedule Change: {{event_name}}';
    final html = _wrapContainer(
      title: 'Schedule Change',
      badgeText: 'SCHEDULE UPDATED',
      badgeColor: '#F59E0B',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Schedule Update</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          Please note that the schedule for <strong>{{event_name}}</strong> has been updated by the organizing team.
        </p>

        <p style="color:#FFFFFF;font-size:14px;font-weight:600;margin-bottom:20px;">
          New Timing: <span style="color:#38BDF8;">{{event_date}} • {{event_time}}</span>
        </p>

        <div style="text-align:center;margin:20px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">View Updated Timetable</a>
        </div>
      ''',
      footerText: 'All your session bookings have been adjusted automatically.',
    );

    final plainText = '''
Schedule Update for {{event_name}}:
New Time: {{event_date}} • {{event_time}}
Venue: {{event_venue}}
Details: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 8. VENUE CHANGE NOTIFICATION
  // ===========================================================================
  static FormattedEmailContent getVenueChange(Map<String, String> data) {
    final subject = '[GroundFlow Alert] Venue Relocation: {{event_name}}';
    final html = _wrapContainer(
      title: 'Venue Relocation',
      badgeText: 'VENUE RELOCATED',
      badgeColor: '#F43F5E',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Venue Changed</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Attention <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          The venue location for <strong>{{event_name}}</strong> has changed to:
        </p>

        <div style="background-color:#201014;border:1px solid #F43F5E55;border-radius:10px;padding:16px;text-align:center;margin-bottom:20px;">
          <p style="color:#F43F5E;font-size:11px;font-weight:800;margin:0 0 4px;">NEW LOCATION</p>
          <p style="color:#FFFFFF;font-size:16px;font-weight:800;margin:0;">{{event_venue}}</p>
        </div>

        <div style="text-align:center;margin:20px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">View Campus Map</a>
        </div>
      ''',
      footerText: 'Please arrive at the new venue on {{event_date}}.',
    );

    final plainText = '''
Venue Change Notice for {{event_name}}:
New Location: {{event_venue}}
Date: {{event_date}} • {{event_time}}
Details: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 9. EVENT CANCELLATION NOTIFICATION
  // ===========================================================================
  static FormattedEmailContent getEventCancellation(Map<String, String> data) {
    final subject = '[GroundFlow Notice] Event Cancellation: {{event_name}}';
    final html = _wrapContainer(
      title: 'Event Cancelled',
      badgeText: 'EVENT CANCELLED',
      badgeColor: '#EF4444',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Event Cancellation Notice</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          We regret to inform you that <strong>{{event_name}}</strong> scheduled for {{event_date}} has been cancelled by the organizers.
        </p>
        <p style="color:#A1A1AA;font-size:13px;line-height:1.5;">
          All registrations and associated digital passes have been archived.
        </p>
      ''',
      footerText: 'For further inquiries, contact {{support_email}}.',
    );

    final plainText = '''
Notice: {{event_name}} has been cancelled.
For questions, contact {{support_email}}.
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 10. SESSION REMINDER
  // ===========================================================================
  static FormattedEmailContent getSessionReminder(Map<String, String> data) {
    final subject = '[GroundFlow] Starting Soon: Your Session at {{event_name}}';
    final html = _wrapContainer(
      title: 'Session Starting',
      badgeText: 'STARTING SOON',
      badgeColor: '#38BDF8',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Session Starting Shortly</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>, your registered breakout session begins soon at {{event_venue}}.
        </p>
      ''',
      footerText: 'Present your pass at the hall entrance.',
    );

    final plainText = '''
Session Starting Soon:
Event: {{event_name}}
Venue: {{event_venue}}
Pass: {{registration_id}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 11. THANK-YOU EMAIL
  // ===========================================================================
  static FormattedEmailContent getThankYou(Map<String, String> data) {
    final subject = 'Thank You for Attending {{event_name}}!';
    final html = _wrapContainer(
      title: 'Thank You',
      badgeText: 'EVENT COMPLETED',
      badgeColor: '#10B981',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Thank You for Participating!</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          Thank you for making <strong>{{event_name}}</strong> an incredible success! We hope you enjoyed the sessions, keynotes, and activities.
        </p>
      ''',
      footerText: 'Hosted on GroundFlow Event Operations Engine.',
    );

    final plainText = '''
Thank you for attending {{event_name}}, {{attendee_name}}!
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 12. FEEDBACK REQUEST
  // ===========================================================================
  static FormattedEmailContent getFeedbackRequest(Map<String, String> data) {
    final subject = '[Feedback] How was your experience at {{event_name}}?';
    final html = _wrapContainer(
      title: 'Event Feedback',
      badgeText: 'YOUR OPINION MATTERS',
      badgeColor: '#A78BFA',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Tell Us Your Feedback</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          Please take 60 seconds to share your thoughts on <strong>{{event_name}}</strong> to help us improve future campus events.
        </p>
        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Share Feedback</a>
        </div>
      ''',
      footerText: 'Your answers are anonymous and help shape our next summit.',
    );

    final plainText = '''
Share feedback for {{event_name}}: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 13. STAFF INVITATION
  // ===========================================================================
  static FormattedEmailContent getStaffInvitation(Map<String, String> data) {
    final subject = '[GroundFlow Ops] Official Staff Assignment: {{event_name}}';
    final html = _wrapContainer(
      title: 'Staff Assignment',
      badgeText: 'OPERATIONS STAFF',
      badgeColor: '#F472B6',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Operations Staff Clearance</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          You have been designated as operational staff for <strong>{{event_name}}</strong>. You now possess clearance to the central GroundFlow operations workspace.
        </p>
        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Open Operations Workspace</a>
        </div>
      ''',
      footerText: 'Internal Operations Use Only • Confidential',
    );

    final plainText = '''
GroundFlow Staff Clearance for {{event_name}}:
Log in to your workspace: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 14. VOLUNTEER INVITATION
  // ===========================================================================
  static FormattedEmailContent getVolunteerInvitation(Map<String, String> data) {
    final subject = '[GroundFlow Squad] Field Volunteer Assignment: {{event_name}}';
    final html = _wrapContainer(
      title: 'Volunteer Assignment',
      badgeText: 'FIELD SQUAD',
      badgeColor: '#10B981',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Volunteer Squad Onboarding</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Welcome to the team, <strong style="color:#FFFFFF;">{{attendee_name}}</strong>!<br>
          You are assigned as a Field Volunteer for <strong>{{event_name}}</strong>.
        </p>
        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Check Tasks & Roster</a>
        </div>
      ''',
      footerText: 'Coordinate with your Department Head on GroundFlow channels.',
    );

    final plainText = '''
Volunteer Assignment for {{event_name}}:
Roster & Duties: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 15. TASK ASSIGNMENT NOTIFICATION
  // ===========================================================================
  static FormattedEmailContent getTaskAssignment(Map<String, String> data) {
    final subject = '[GroundFlow Task] New Operational Duty Assigned: {{event_name}}';
    final html = _wrapContainer(
      title: 'Task Assigned',
      badgeText: 'TASK ASSIGNED',
      badgeColor: '#38BDF8',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">New Duty Assigned</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>, you have been assigned an operational task for <strong>{{event_name}}</strong>.
        </p>
        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">View Task Details</a>
        </div>
      ''',
      footerText: 'GroundFlow Live Operations Task Tracker',
    );

    final plainText = '''
New Task Assigned for {{event_name}}:
View details: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }

  // ===========================================================================
  // 16. APPROVAL NOTIFICATION
  // ===========================================================================
  static FormattedEmailContent getApprovalNotification(Map<String, String> data) {
    final subject = '[GroundFlow Approval] Action Required: Budget or Stage Sign-off for {{event_name}}';
    final html = _wrapContainer(
      title: 'Approval Required',
      badgeText: 'ACTION REQUIRED',
      badgeColor: '#F59E0B',
      bodyHtml: '''
        <h1 style="color:#FFFFFF;font-size:22px;font-weight:800;margin:0 0 10px;">Approval Sign-off Required</h1>
        <p style="color:#A1A1AA;font-size:14px;line-height:1.6;margin:0 0 20px;">
          Hello <strong style="color:#FFFFFF;">{{attendee_name}}</strong>,<br>
          A department stage or budget expenditure for <strong>{{event_name}}</strong> requires your executive sign-off.
        </p>
        <div style="text-align:center;margin:24px 0 10px;">
          <a href="{{event_link}}" style="display:inline-block;background-color:#FFFFFF;color:#000000;font-size:14px;font-weight:800;padding:12px 28px;border-radius:8px;text-decoration:none;">Review & Approve</a>
        </div>
      ''',
      footerText: 'Multi-Tier Governance Protocol • GroundFlow',
    );

    final plainText = '''
Approval Required for {{event_name}}:
Review in workspace: {{event_link}}
''';

    return FormattedEmailContent(
      subject: GmailAutomationService.substitutePlaceholders(subject, data),
      html: GmailAutomationService.substitutePlaceholders(html, data),
      plainText: GmailAutomationService.substitutePlaceholders(plainText, data),
    );
  }
}
