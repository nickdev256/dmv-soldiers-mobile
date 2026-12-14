
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  void _goBack(BuildContext context) {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _goBack(context),
          tooltip: 'Back to Home',
        ),
        title: const Text(
          'Privacy Policy',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DMV Soldiers Fan App',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Privacy Policy',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 24),
            _PolicySection(
              title: '1. Introduction',
              content:
              'This Privacy Policy explains how the DMV Soldiers Fan App may collect, use and protect information provided by its users.',
            ),
            _PolicySection(
              title: '2. Information We Collect',
              content:
              'Information may include your name, email address, phone number, profile details and information you submit through app features such as Ask the Coach.',
            ),
            _PolicySection(
              title: '3. How Information Is Used',
              content:
              'Information may be used to manage user accounts, provide app features, communicate team announcements, respond to questions and improve the fan experience.',
            ),
            _PolicySection(
              title: '4. Sharing of Information',
              content:
              'Personal information should only be shared with authorized service providers or where required by applicable law. It should not be sold to third parties.',
            ),
            _PolicySection(
              title: '5. Data Security',
              content:
              'Reasonable technical and organizational safeguards should be used to protect personal information against unauthorized access, loss or misuse.',
            ),
            _PolicySection(
              title: '6. Your Choices',
              content:
              'You may contact the app administrators to request access to, correction of or deletion of your personal information, subject to applicable legal requirements.',
            ),
            _PolicySection(
              title: '7. Contact',
              content:
              'For privacy questions or requests, contact the DMV Soldiers administration through its official communication channels.',
            ),
            SizedBox(height: 20),
            Text(
              'This is a draft policy. The club must review and approve it before public release.',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              height: 1.6,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
