
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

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
          'Terms of Service',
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
              'Terms of Service',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 24),
            _TermsSection(
              title: '1. Acceptance of Terms',
              content:
              'By accessing or using the DMV Soldiers Fan App, you agree to comply with these terms. If you do not agree, please discontinue use of the app.',
            ),
            _TermsSection(
              title: '2. User Accounts',
              content:
              'You are responsible for maintaining the confidentiality of your account credentials and for activities carried out through your account.',
            ),
            _TermsSection(
              title: '3. Acceptable Use',
              content:
              'Users must not use the app to post unlawful, abusive, threatening, misleading or harmful content, or to interfere with the proper operation of the app.',
            ),
            _TermsSection(
              title: '4. User Submissions',
              content:
              'Questions, messages and other content submitted through the app may be reviewed by authorized administrators before being shared or answered.',
            ),
            _TermsSection(
              title: '5. Intellectual Property',
              content:
              'Team names, logos, photographs, videos and other materials may be protected by intellectual property rights. Users must obtain permission before reproducing protected materials.',
            ),
            _TermsSection(
              title: '6. External Services',
              content:
              'The app may link to external websites and services, including ticketing and video streaming providers. Their own terms and privacy policies apply when you use those services.',
            ),
            _TermsSection(
              title: '7. Changes to the App',
              content:
              'Features and content may be updated, changed or removed as the app develops.',
            ),
            _TermsSection(
              title: '8. Contact',
              content:
              'For questions about these terms, contact the DMV Soldiers administration through its official communication channels.',
            ),
            SizedBox(height: 20),
            Text(
              'This is a draft. The club should review and approve these terms before public release.',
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

class _TermsSection extends StatelessWidget {
  final String title;
  final String content;

  const _TermsSection({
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
