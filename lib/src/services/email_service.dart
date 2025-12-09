import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';

class EmailService {
  static final List<String> scopes = <String>[
    gmail.GmailApi.gmailReadonlyScope,
    gmail.GmailApi.gmailSendScope,
  ];

  static final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: scopes);

  /// Fetch unread emails for debugging/verification.
  static Future<void> signInAndFetchEmails() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        print('User cancelled sign-in.');
        return;
      }

      print('✅ Signed in as: ${account.email}');
      final authHeaders = await account.authHeaders;
      final client = _authenticatedClient(authHeaders);
      try {
        final gmailApi = gmail.GmailApi(client);
        final messages = await gmailApi.users.messages.list(
          'me',
          q: 'is:unread',
        );
        print('📬 Unread messages count: ${messages.messages?.length ?? 0}');

        if (messages.messages != null && messages.messages!.isNotEmpty) {
          for (final msg in messages.messages!) {
            final message = await gmailApi.users.messages.get('me', msg.id!);
            print('📧 Subject: ${_extractSubject(message.payload?.headers)}');
          }
        }
      } finally {
        client.close();
      }
    } catch (e) {
      print('❌ Error fetching Gmail: $e');
    }
  }

  static Future<void> sendTestEmail(String toEmail) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return;

      final authHeaders = await account.authHeaders;
      final client = _authenticatedClient(authHeaders);
      try {
        final gmailApi = gmail.GmailApi(client);
        final message = _buildMessage(
          from: account.email,
          to: toEmail,
          subject: 'Test Email from e_referral_new App',
          body: 'This is a test email sent from your Flutter app!',
        );

        await gmailApi.users.messages.send(message, 'me');
        print('✅ Test email sent to $toEmail');
      } finally {
        client.close();
      }
    } catch (e) {
      print('❌ Error sending email: $e');
    }
  }

  /// Sends a beautiful HTML referral notification email with all required details.
  static Future<void> sendReferralNotification({
    required String toEmail,
    required String recipientName,
    required String patientId,
    required String patientName,
    required String fromFacilityName,
    required String? fromFacilityContact,
    required String? fromFacilityEmail,
    required String toFacilityName,
    required String? toFacilityContact,
    required String? toFacilityEmail,
    required String location,
    required String priority,
    required String status,
    required String? reason,
    required String referralId,
    String? referralType,
    String? diagnosis,
    DateTime? createdAt,
  }) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('User cancelled Google sign-in.');
      }

      final authHeaders = await account.authHeaders;
      final client = _authenticatedClient(authHeaders);
      try {
        final gmailApi = gmail.GmailApi(client);
        final subject =
            '🚨 New Referral #$referralId - ${priority.toUpperCase()} Priority';

        final htmlBody = _buildReferralEmailHTML(
          recipientName: recipientName,
          patientId: patientId,
          patientName: patientName,
          fromFacilityName: fromFacilityName,
          fromFacilityContact: fromFacilityContact ?? 'N/A',
          fromFacilityEmail: fromFacilityEmail ?? 'N/A',
          toFacilityName: toFacilityName,
          toFacilityContact: toFacilityContact ?? 'N/A',
          toFacilityEmail: toFacilityEmail ?? 'N/A',
          location: location,
          priority: priority,
          status: status,
          reason: reason ?? 'Not specified',
          referralId: referralId,
          referralType: referralType ?? 'Consultation',
          diagnosis: diagnosis,
          createdAt: createdAt ?? DateTime.now(),
        );

        final message = _buildHTMLMessage(
          from: account.email,
          to: toEmail,
          subject: subject,
          htmlBody: htmlBody,
        );

        await gmailApi.users.messages.send(message, 'me');
        print('📨 Beautiful referral email sent to $toEmail');
      } finally {
        client.close();
      }
    } catch (e) {
      print('❌ Error sending referral notification: $e');
      rethrow;
    }
  }

  static http.Client _authenticatedClient(Map<String, String> headers) {
    final ioClient = IOClient(HttpClient());
    return _AuthenticatedClient(ioClient, headers);
  }

  static gmail.Message _buildMessage({
    required String from,
    required String to,
    required String subject,
    required String body,
  }) {
    final message =
        '''
From: $from
To: $to
Subject: $subject
Content-Type: text/plain; charset="utf-8"

$body
''';

    final raw = base64UrlEncode(utf8.encode(message)).replaceAll('=', '');
    return gmail.Message(raw: raw);
  }

  static gmail.Message _buildHTMLMessage({
    required String from,
    required String to,
    required String subject,
    required String htmlBody,
  }) {
    final message =
        '''
From: $from
To: $to
Subject: $subject
Content-Type: text/html; charset="utf-8"
MIME-Version: 1.0

$htmlBody
''';

    final raw = base64UrlEncode(utf8.encode(message)).replaceAll('=', '');
    return gmail.Message(raw: raw);
  }

  /// Builds a beautiful HTML email template for referral notifications
  static String _buildReferralEmailHTML({
    required String recipientName,
    required String patientId,
    required String patientName,
    required String fromFacilityName,
    required String fromFacilityContact,
    required String fromFacilityEmail,
    required String toFacilityName,
    required String toFacilityContact,
    required String toFacilityEmail,
    required String location,
    required String priority,
    required String status,
    required String reason,
    required String referralId,
    required String referralType,
    String? diagnosis,
    required DateTime createdAt,
  }) {
    // Get priority color
    String priorityColor;
    String priorityBgColor;
    switch (priority.toLowerCase()) {
      case 'urgent':
        priorityColor = '#DC2626';
        priorityBgColor = '#FEE2E2';
        break;
      case 'high':
        priorityColor = '#EA580C';
        priorityBgColor = '#FFEDD5';
        break;
      case 'medium':
        priorityColor = '#2563EB';
        priorityBgColor = '#DBEAFE';
        break;
      default:
        priorityColor = '#059669';
        priorityBgColor = '#D1FAE5';
    }

    // Get status color
    String statusColor;
    String statusBgColor;
    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = '#F59E0B';
        statusBgColor = '#FEF3C7';
        break;
      case 'approved':
      case 'accepted':
        statusColor = '#059669';
        statusBgColor = '#D1FAE5';
        break;
      case 'rejected':
        statusColor = '#DC2626';
        statusBgColor = '#FEE2E2';
        break;
      case 'completed':
        statusColor = '#2563EB';
        statusBgColor = '#DBEAFE';
        break;
      default:
        statusColor = '#6B7280';
        statusBgColor = '#F3F4F6';
    }

    final formattedDate = DateFormat(
      'MMMM dd, yyyy • hh:mm a',
    ).format(createdAt);

    return '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Referral Notification</title>
</head>
<body style="margin: 0; padding: 0; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f5f5f5;">
    <table role="presentation" style="width: 100%; border-collapse: collapse; background-color: #f5f5f5;">
        <tr>
            <td align="center" style="padding: 40px 20px;">
                <table role="presentation" style="max-width: 600px; width: 100%; border-collapse: collapse; background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); overflow: hidden;">
                    <!-- Header -->
                    <tr>
                        <td style="background: linear-gradient(135deg, #2563EB 0%, #1E40AF 100%); padding: 30px; text-align: center;">
                            <h1 style="margin: 0; color: #ffffff; font-size: 28px; font-weight: 700; letter-spacing: 0.5px;">
                                🏥 E-Referral System
                            </h1>
                            <p style="margin: 10px 0 0 0; color: #E0E7FF; font-size: 16px;">
                                Healthcare Referral Notification
                            </p>
                        </td>
                    </tr>
                    
                    <!-- Greeting -->
                    <tr>
                        <td style="padding: 30px 30px 20px 30px;">
                            <p style="margin: 0; color: #1F2937; font-size: 16px; line-height: 1.6;">
                                Hello <strong>$recipientName</strong>,
                            </p>
                            <p style="margin: 15px 0 0 0; color: #4B5563; font-size: 15px; line-height: 1.6;">
                                You have received a new referral. Please review the details below.
                            </p>
                        </td>
                    </tr>

                    <!-- Priority & Status Badges -->
                    <tr>
                        <td style="padding: 0 30px 20px 30px;">
                            <table role="presentation" style="width: 100%; border-collapse: collapse;">
                                <tr>
                                    <td style="width: 50%; padding-right: 10px;">
                                        <div style="background-color: $priorityBgColor; border-left: 4px solid $priorityColor; padding: 12px 16px; border-radius: 8px;">
                                            <p style="margin: 0; color: #6B7280; font-size: 12px; text-transform: uppercase; letter-spacing: 0.5px; font-weight: 600;">
                                                Priority
                                            </p>
                                            <p style="margin: 5px 0 0 0; color: $priorityColor; font-size: 18px; font-weight: 700;">
                                                ${priority.toUpperCase()}
                                            </p>
                                        </div>
                                    </td>
                                    <td style="width: 50%; padding-left: 10px;">
                                        <div style="background-color: $statusBgColor; border-left: 4px solid $statusColor; padding: 12px 16px; border-radius: 8px;">
                                            <p style="margin: 0; color: #6B7280; font-size: 12px; text-transform: uppercase; letter-spacing: 0.5px; font-weight: 600;">
                                                Status
                                            </p>
                                            <p style="margin: 5px 0 0 0; color: $statusColor; font-size: 18px; font-weight: 700;">
                                                ${status.toUpperCase()}
                                            </p>
                                        </div>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>

                    <!-- Patient Information Card -->
                    <tr>
                        <td style="padding: 0 30px 20px 30px;">
                            <div style="background-color: #F9FAFB; border-radius: 10px; padding: 20px; border: 1px solid #E5E7EB;">
                                <h2 style="margin: 0 0 15px 0; color: #1F2937; font-size: 18px; font-weight: 700; display: flex; align-items: center;">
                                    <span style="margin-right: 10px;">👤</span> Patient Information
                                </h2>
                                <table role="presentation" style="width: 100%; border-collapse: collapse;">
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; width: 140px; font-weight: 600;">
                                            Patient ID:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px; font-weight: 600;">
                                            $patientId
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Patient Name:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px; font-weight: 600;">
                                            $patientName
                                        </td>
                                    </tr>
                                    ${diagnosis != null ? '''
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Diagnosis:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            $diagnosis
                                        </td>
                                    </tr>
                                    ''' : ''}
                                </table>
                            </div>
                        </td>
                    </tr>

                    <!-- From Hospital Card -->
                    <tr>
                        <td style="padding: 0 30px 20px 30px;">
                            <div style="background-color: #EFF6FF; border-radius: 10px; padding: 20px; border: 1px solid #BFDBFE;">
                                <h2 style="margin: 0 0 15px 0; color: #1F2937; font-size: 18px; font-weight: 700; display: flex; align-items: center;">
                                    <span style="margin-right: 10px;">📤</span> From Hospital
                                </h2>
                                <table role="presentation" style="width: 100%; border-collapse: collapse;">
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; width: 140px; font-weight: 600;">
                                            Facility Name:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px; font-weight: 600;">
                                            $fromFacilityName
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Contact:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            📞 $fromFacilityContact
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Email:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            ✉️ $fromFacilityEmail
                                        </td>
                                    </tr>
                                </table>
                            </div>
                        </td>
                    </tr>

                    <!-- To Hospital Card -->
                    <tr>
                        <td style="padding: 0 30px 20px 30px;">
                            <div style="background-color: #F0FDF4; border-radius: 10px; padding: 20px; border: 1px solid #BBF7D0;">
                                <h2 style="margin: 0 0 15px 0; color: #1F2937; font-size: 18px; font-weight: 700; display: flex; align-items: center;">
                                    <span style="margin-right: 10px;">📥</span> To Hospital
                                </h2>
                                <table role="presentation" style="width: 100%; border-collapse: collapse;">
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; width: 140px; font-weight: 600;">
                                            Facility Name:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px; font-weight: 600;">
                                            $toFacilityName
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Contact:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            📞 $toFacilityContact
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Email:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            ✉️ $toFacilityEmail
                                        </td>
                                    </tr>
                                </table>
                            </div>
                        </td>
                    </tr>

                    <!-- Location & Referral Details -->
                    <tr>
                        <td style="padding: 0 30px 20px 30px;">
                            <div style="background-color: #F9FAFB; border-radius: 10px; padding: 20px; border: 1px solid #E5E7EB;">
                                <h2 style="margin: 0 0 15px 0; color: #1F2937; font-size: 18px; font-weight: 700; display: flex; align-items: center;">
                                    <span style="margin-right: 10px;">📍</span> Referral Details
                                </h2>
                                <table role="presentation" style="width: 100%; border-collapse: collapse;">
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; width: 140px; font-weight: 600;">
                                            Referral ID:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px; font-weight: 600; font-family: monospace;">
                                            #$referralId
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Location:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            📍 $location
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Referral Type:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            $referralType
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Reason:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            $reason
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding: 8px 0; color: #6B7280; font-size: 14px; font-weight: 600;">
                                            Created:
                                        </td>
                                        <td style="padding: 8px 0; color: #1F2937; font-size: 14px;">
                                            🕐 $formattedDate
                                        </td>
                                    </tr>
                                </table>
                            </div>
                        </td>
                    </tr>

                
                    <!-- Footer -->
                    <tr>
                        <td style="padding: 20px 30px; background-color: #F9FAFB; border-top: 1px solid #E5E7EB; text-align: center;">
                            <p style="margin: 0; color: #6B7280; font-size: 12px; line-height: 1.6;">
                                © ${DateTime.now().year} E-Referral System. All rights reserved.<br>
                                This is an automated email. Please do not reply to this message.
                            </p>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
''';
  }

  static String _extractSubject(List<gmail.MessagePartHeader>? headers) {
    final subjectHeader = headers?.firstWhere(
      (h) => h.name?.toLowerCase() == 'subject',
      orElse: () =>
          gmail.MessagePartHeader(name: 'subject', value: 'No subject'),
    );
    return subjectHeader?.value ?? 'No subject';
  }

  /// Send password reset email via Gmail
  static Future<void> sendPasswordResetEmail({
    required String toEmail,
    required String resetCode,
  }) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('User cancelled Google sign-in.');
      }

      final authHeaders = await account.authHeaders;
      final client = _authenticatedClient(authHeaders);
      try {
        final gmailApi = gmail.GmailApi(client);
        final subject = 'E-Referral Password Reset Code';
        final body =
            '''
Hello,

You requested a password reset for your E-Referral account.

Your password reset code is: $resetCode

This code will expire in 10 minutes.

If you did not request this password reset, please ignore this email or contact support.

Regards,
E-Referral System
''';

        final message = _buildMessage(
          from: account.email,
          to: toEmail,
          subject: subject,
          body: body,
        );

        await gmailApi.users.messages.send(message, 'me');
        print('📨 Password reset email sent to $toEmail');
      } finally {
        client.close();
      }
    } catch (e) {
      print('❌ Error sending password reset email: $e');
      rethrow;
    }
  }

  /// Send error notification email when login fails
  static Future<void> sendLoginErrorNotification({
    required String toEmail,
    required String errorType,
  }) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('User cancelled Google sign-in.');
      }

      final authHeaders = await account.authHeaders;
      final client = _authenticatedClient(authHeaders);
      try {
        final gmailApi = gmail.GmailApi(client);
        final subject = 'E-Referral Login Alert';
        final body =
            '''
Hello,

We detected a login attempt on your E-Referral account that failed.

Error Type: $errorType
Email: $toEmail
Time: ${DateTime.now().toString()}

If this was you and you forgot your password, please use the "Forgot Password" option in the app.

If this was not you, please secure your account immediately.

Regards,
E-Referral System
''';

        final message = _buildMessage(
          from: account.email,
          to: toEmail,
          subject: subject,
          body: body,
        );

        await gmailApi.users.messages.send(message, 'me');
        print('📨 Login error notification sent to $toEmail');
      } finally {
        client.close();
      }
    } catch (e) {
      print('❌ Error sending login error notification: $e');
      rethrow;
    }
  }
}

class _AuthenticatedClient extends http.BaseClient {
  _AuthenticatedClient(this._inner, this._headers);

  final http.Client _inner;
  final Map<String, String> _headers;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
