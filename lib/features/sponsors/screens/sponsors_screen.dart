import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/utils/links.dart';
import '../../../shared/widgets/empty_state.dart';
import '../models/sponsor.dart';
import '../../../shared/widgets/photo_header.dart';

class SponsorsScreen extends StatelessWidget {
  const SponsorsScreen({super.key, this.sponsors});

  /// Null until sponsors come from the CMS.
  final List<Sponsor>? sponsors;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = sponsors ?? const <Sponsor>[];
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => _goBack(context),
          tooltip: 'Back',
        ),
        title: const Text('Our Partners'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PhotoCard(
                    image: TeamPhotos.teamPartners,
                    // Team, coaches and partners: keep their faces in view.
                    alignment: const Alignment(0, 0.4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.handshake_outlined,
                          color: Color(0xFFFFB27A),
                          size: 30,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'POWERED BY OUR PARTNERS',
                          style: text.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'These businesses help keep DMV Soldiers on the '
                          'court. Show them some love.',
                          style: text.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (items.isEmpty)
                    const EmptyState(
                      icon: Icons.storefront_outlined,
                      title: 'Partners coming soon',
                      message:
                          'Our sponsors and partners will be listed here '
                          'with links to their businesses.',
                    )
                  else
                    for (final s in items) _SponsorCard(s),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SponsorCard extends StatelessWidget {
  const _SponsorCard(this.s);
  final Sponsor s;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final url = s.websiteUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: url == null ? null : () => openExternalLink(context, url),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: s.logoUrl == null
                      ? Center(
                          child: Text(
                            s.initials,
                            style: text.titleLarge?.copyWith(
                              color: const Color(0xFF12283D),
                            ),
                          ),
                        )
                      : Image.network(
                          s.logoUrl!,
                          fit: BoxFit.contain,
                          semanticLabel: '${s.name} logo',
                          errorBuilder: (_, _, _) =>
                              Center(child: Text(s.initials)),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.tier.toUpperCase(),
                        style: text.labelSmall?.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(s.name, style: text.titleMedium),
                      if (s.blurb != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          s.blurb!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                if (url != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
