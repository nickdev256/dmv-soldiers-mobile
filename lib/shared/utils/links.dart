import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a web link (tickets, live stream...) in the phone's browser or
/// app, with a friendly message if it is missing or cannot open.
Future<void> openExternalLink(BuildContext context, String? url) async {
  if (url == null || url.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Not available yet. Check back closer to game day.'),
      ),
    );
    return;
  }

  final uri = Uri.tryParse(url);

  if (uri == null ||
      !uri.hasScheme ||
      !['http', 'https'].contains(uri.scheme)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This link could not be opened.')),
    );
    return;
  }

  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this link.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this link.')),
      );
    }
  }
}
