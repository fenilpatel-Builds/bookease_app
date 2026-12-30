import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactActions {
  static String normalizePhoneForWhatsApp(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (digits.length == 10) return '91$digits';
    return digits;
  }

  static Future<void> callPatient(BuildContext context, String rawPhone) async {
    final clean = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.isEmpty) {
      _toast(context, 'No phone number saved for this patient.');
      return;
    }
    final uri = Uri(scheme: 'tel', path: clean);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _toast(context, 'Could not open phone dialer.');
    }
  }

  static Future<void> openWhatsApp(
    BuildContext context,
    String rawPhone,
    String message,
  ) async {
    final waPhone = normalizePhoneForWhatsApp(rawPhone);
    if (waPhone.isEmpty) {
      await Clipboard.setData(ClipboardData(text: message));
      if (context.mounted) {
        _toast(context, 'No phone number — message copied to clipboard.');
      }
      return;
    }
    final uri = Uri.parse(
      'https://wa.me/$waPhone?text=${Uri.encodeComponent(message)}',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      await Clipboard.setData(ClipboardData(text: message));
      if (context.mounted) {
        _toast(context, 'WhatsApp unavailable — message copied to clipboard.');
      }
    }
  }

  static void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
