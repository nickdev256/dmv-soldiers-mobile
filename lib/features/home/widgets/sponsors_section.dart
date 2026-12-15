import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class SponsorsSection extends StatefulWidget {
  const SponsorsSection({super.key});

  @override
  State<SponsorsSection> createState() => _SponsorsSectionState();
}

class _SponsorsSectionState extends State<SponsorsSection> {
  bool _showAll = false;

  // Demo content. Replace with actual sponsor records from the CMS.
  final List<_Sponsor> _sponsors = const [
    _Sponsor(
      name: 'Official Team Partner',
      category: 'Official Partner',
      icon: Icons.handshake_outlined,
    ),
    _Sponsor(
      name: 'Community Supporter',
      category: 'Community Partner',
      icon: Icons.groups_outlined,
    ),
    _Sponsor(
      name: 'Sports Development Partner',
      category: 'Sports Partner',
      icon: Icons.sports_basketball_outlined,
    ),
    _Sponsor(
      name: 'Media Partner',
      category: 'Media Partner',
      icon: Icons.campaign_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visibleSponsors = _showAll ? _sponsors : _sponsors.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Our Sponsors & Partners',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
              child: Text(
                _showAll ? 'Show less' : 'View all',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.handshake_outlined,
                      color: AppColors.primary,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stronger Together',
                          style: TextStyle(
                            color: AppColors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Recognising the partners behind our journey.',
                          style: TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Divider(color: AppColors.outlineVariant),
              const SizedBox(height: 12),

              // Two cards per row; each row grows to fit larger text sizes.
              for (var i = 0; i < visibleSponsors.length; i += 2)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _SponsorCard(sponsor: visibleSponsors[i]),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: i + 1 < visibleSponsors.length
                              ? _SponsorCard(sponsor: visibleSponsors[i + 1])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Thank you for supporting DMV Soldiers and helping us grow.',
                        style: TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Sponsor {
  final String name;
  final String category;
  final IconData icon;

  const _Sponsor({
    required this.name,
    required this.category,
    required this.icon,
  });
}

class _SponsorCard extends StatelessWidget {
  final _Sponsor sponsor;

  const _SponsorCard({required this.sponsor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(sponsor.icon, color: AppColors.secondary, size: 23),
          ),
          const SizedBox(height: 9),
          Text(
            sponsor.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sponsor.category,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
