import 'package:flutter/material.dart';

import '../widgets/legal_page.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contact = LegalInfo.contact;
    return LegalPage(
      title: 'Terms of Service',
      summary: const [
        'You must be 13 or older to create an account.',
        'Keep your account secure and be respectful.',
        'Team names, logos and photos belong to DMV Soldiers.',
        'Tickets and live streams are provided by other companies.',
      ],
      sections: [
        const LegalSection('Agreeing to these terms', [
          'By creating an account or using the DMV Soldiers Fan App, you '
              'agree to these terms and to our Privacy Policy. If you do '
              'not agree, please do not use the app.',
        ]),
        const LegalSection('Who can use the app', [
          'You must be at least 13 years old to create an account. If you '
              'are under 18, you confirm that a parent or guardian has '
              'agreed to these terms for you.',
        ]),
        const LegalSection('Your account', [
          'Give accurate information when you sign up, keep your password '
              'private and tell us if you think someone else is using your '
              'account. You are responsible for what happens under your '
              'account.',
        ]),
        const LegalSection(
          'Be a good teammate',
          ['When using the app, you agree not to:'],
          bullets: [
            'Post anything unlawful, hateful, threatening, harassing or '
                'misleading.',
            'Pretend to be someone else, including a player or coach.',
            'Share other people\'s personal information.',
            'Try to break, overload or get unauthorized access to the app.',
            'Use the app to advertise or spam.',
          ],
        ),
        const LegalSection('Questions you send', [
          'Questions sent through Ask the Coach are reviewed by the team '
              'before they are answered. By sending one, you allow DMV '
              'Soldiers to answer and share it, with your first name, in '
              'team updates. We may decline to answer any question.',
        ]),
        const LegalSection('Team content', [
          'The DMV Soldiers name, logo, photos, videos and other content in '
              'the app belong to DMV Soldiers or its partners. You may view '
              'and share them for personal, non-commercial use, but not '
              'copy, sell or change them without permission.',
        ]),
        const LegalSection('Tickets, streams and partners', [
          'Ticket sales, live streams and partner offers are provided by '
              'other companies. Their own terms and prices apply, and DMV '
              'Soldiers is not responsible for their services.',
        ]),
        const LegalSection('Game information', [
          'We work hard to keep schedules, scores and rosters accurate, but '
              'games can move and details can change. Always check official '
              'announcements before traveling to a game.',
        ]),
        const LegalSection('The app is provided "as is"', [
          'The app is provided as is and as available. To the extent the '
              'law allows, DMV Soldiers is not liable for indirect or '
              'consequential losses from using the app, or for times when '
              'it is unavailable.',
        ]),
        const LegalSection('Closing accounts', [
          'You can delete your account at any time in Account Settings. We '
              'may suspend or close accounts that break these terms.',
        ]),
        const LegalSection('Changes', [
          'We may update the app and these terms. If we make important '
              'changes, we will tell you in the app first. Using the app '
              'after that means you accept the new terms.',
        ]),
        LegalSection('Contact us', [
          'Questions about these terms? Contact $contact.',
        ]),
      ],
    );
  }
}
