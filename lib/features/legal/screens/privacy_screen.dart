import 'package:flutter/material.dart';

import '../widgets/legal_page.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contact = LegalInfo.contact;
    return LegalPage(
      title: 'Privacy Policy',
      summary: const [
        'We collect only what we need to run your fan account.',
        'We never sell your personal information or share it for ads.',
        'The app is for fans aged 13 and older.',
        'You can see, fix or delete your information at any time.',
      ],
      sections: [
        const LegalSection('Who we are', [
          'This policy explains how the DMV Soldiers Fan App ("the app", '
              '"we", "us") collects, uses and protects your information. '
              'The app is run for the DMV Soldiers basketball team.',
        ]),
        const LegalSection(
          'Information we collect',
          ['We collect the following when you use the app:'],
          bullets: [
            'Account details: your first and last name, email address, '
                'phone number and password (stored encrypted).',
            'Profile picture, if you choose to add one.',
            'Your alert choices, such as game reminders and news updates.',
            'Questions you send through Ask the Coach.',
            'Basic technical information needed to keep you signed in, '
                'such as session tokens.',
          ],
        ),
        const LegalSection(
          'How we use it',
          [],
          bullets: [
            'To create and secure your account and sign you in.',
            'To show your profile and send the alerts you have chosen.',
            'To read and answer questions you send to the coach.',
            'To keep the app safe and fix problems.',
          ],
        ),
        const LegalSection('Who we share it with', [
          'We do not sell your personal information, and we do not share '
              'it for cross-context behavioral advertising.',
          'We use trusted service providers who process data only on our '
              'behalf, such as Supabase, which hosts our accounts and '
              'database. We may also share information when the law '
              'requires it.',
          'Links to tickets, live streams or partner websites open services '
              'run by others. Their own privacy policies apply there.',
        ]),
        const LegalSection('Children', [
          'The app is not meant for children under 13, and we do not '
              'knowingly collect personal information from them. If you '
              'believe a child under 13 has created an account, contact us '
              'and we will delete it.',
        ]),
        const LegalSection('How long we keep it', [
          'We keep your information while your account is open. When you '
              'delete your account, we delete your personal information '
              'within 30 days, unless the law requires us to keep part of '
              'it longer.',
        ]),
        LegalSection(
          'Your privacy rights',
          [
            'You can update your name, phone number and picture in Profile, '
                'and delete your account in Account Settings.',
            'If you live in California, the California Consumer Privacy Act '
                '(CCPA) gives you the right to:',
          ],
          bullets: const [
            'Know what personal information we collect, use and disclose.',
            'Ask us to delete your personal information.',
            'Ask us to correct inaccurate personal information.',
            'Opt out of the sale or sharing of your personal information. '
                'We do not sell or share it, so there is nothing to opt '
                'out of.',
            'Limit the use of sensitive personal information. We do not '
                'collect sensitive personal information as defined by the '
                'CCPA.',
            'Not be treated differently for using any of these rights.',
          ],
        ),
        LegalSection('Making a request', [
          'To make a privacy request, contact $contact. We may need to '
              'confirm your identity first, usually by checking the email '
              'on your account. You may also use an authorized agent. We '
              'will respond within 45 days.',
          'Fans in other states with similar privacy laws, including '
              'Virginia, can make the same requests.',
        ]),
        const LegalSection('Keeping your data safe', [
          'Your information is sent over encrypted connections and stored '
              'with access controls. No system is perfectly secure, so '
              'please use a strong password that you do not use anywhere '
              'else.',
        ]),
        const LegalSection('Changes to this policy', [
          'If we make important changes, we will tell you in the app before '
              'they take effect. The date at the top shows when this policy '
              'was last updated.',
        ]),
        LegalSection('Contact us', [
          'Questions about your privacy? Contact $contact.',
        ]),
      ],
    );
  }
}
