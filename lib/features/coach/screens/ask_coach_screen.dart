import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/photo_header.dart';

class AskCoachScreen extends StatefulWidget {
  const AskCoachScreen({super.key});

  @override
  State<AskCoachScreen> createState() => _AskCoachScreenState();
}

class _AskCoachScreenState extends State<AskCoachScreen> {
  static const _topics = [
    'Game day',
    'Training',
    'Players',
    'Tryouts',
    'Other',
  ];
  static const _maxLength = 1000;

  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  String? _topic;
  bool _showTopicError = false;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _submit() {
    setState(() => _showTopicError = _topic == null);
    final valid = _formKey.currentState!.validate();
    if (!valid || _topic == null) return;

    // Not connected yet: questions are not stored or sent anywhere.
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.schedule_send_rounded, color: AppColors.primary),
        title: const Text('Almost there'),
        content: const Text(
          'Your question looks great. Sending questions to the coach is '
          'switching on soon, so it has not been sent yet.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goBack,
          tooltip: 'Back',
        ),
        title: const Text('Ask the Coach'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PhotoCard(
                        image: TeamPhotos.coachHuddle,
                        alignment: const Alignment(-0.3, -0.4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GOT A QUESTION\nFOR COACH?',
                                    style: text.headlineSmall?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Ask about the team, training or game '
                                    'day. The best ones get answered in '
                                    'team updates.',
                                    style: text.bodyMedium?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.78,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.sports_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      LabeledField(
                        label: 'Topic',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final t in _topics)
                              ChoiceChip(
                                label: Text(t),
                                selected: _topic == t,
                                onSelected: (_) => setState(() {
                                  _topic = t;
                                  _showTopicError = false;
                                }),
                              ),
                          ],
                        ),
                      ),
                      if (_showTopicError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            'Pick a topic.',
                            style: text.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),
                      LabeledField(
                        label: 'Your question',
                        child: TextFormField(
                          controller: _questionController,
                          minLines: 5,
                          maxLines: 9,
                          maxLength: _maxLength,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            hintText: 'What would you like to ask?',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 10) {
                              return 'Write at least 10 characters.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Questions are read by the team before they are '
                              'answered. Keep it friendly and do not share '
                              'personal details like your address or phone.',
                              style: text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 20),
                        label: const Text('Send question'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
