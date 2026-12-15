import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/skeleton.dart';

class LatestNews extends StatefulWidget {
  const LatestNews({
    super.key,
    this.onSeeAll,
    this.onArticleTap,
    this.articles,
    this.horizontal = false,
  });

  /// Shows the stories side by side in a swipeable row (used on Home).
  final bool horizontal;

  final VoidCallback? onSeeAll;
  final ValueChanged<NewsArticle>? onArticleTap;
  final List<NewsArticle>? articles;

  @override
  State<LatestNews> createState() => _LatestNewsState();
}

class _LatestNewsState extends State<LatestNews> {
  bool _showAll = false;

  late final List<NewsArticle> _demoArticles = [
    NewsArticle(
      category: 'TEAM NEWS',
      title: 'Welcome to the DMV Soldiers Fan Community',
      description:
          'Stay connected with the team. Follow announcements, '
          'match updates, player news and everything happening '
          'around DMV Soldiers.',
      date: 'Team announcement',
      icon: Icons.sports_basketball_outlined,
    ),
    NewsArticle(
      category: 'COMMUNITY',
      title: 'Building Stronger Basketball Communities',
      description:
          'Discover community activities, development programmes '
          'and initiatives supported by DMV Soldiers.',
      date: 'Community update',
      icon: Icons.groups_outlined,
    ),
    NewsArticle(
      category: 'MATCH UPDATES',
      title: 'Follow Every Game-Day Moment',
      description:
          'Keep up with upcoming fixtures, game results and '
          'important announcements throughout the season.',
      date: 'Game-day updates',
      icon: Icons.emoji_events_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final articles = widget.articles ?? _demoArticles;
    final visibleArticles = _showAll ? articles : articles.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Latest News',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            TextButton(
              onPressed:
                  widget.onSeeAll ??
                  () {
                    setState(() {
                      _showAll = !_showAll;
                    });
                  },
              child: Text(
                widget.onSeeAll != null || !_showAll ? 'See all' : 'Show less',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (articles.isEmpty)
          _buildEmptyState()
        else if (widget.horizontal)
          // Swipeable row; every card in it grows to the tallest one, so
          // larger text sizes never cut anything off.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, article) in articles.indexed) ...[
                    if (i > 0) const SizedBox(width: 14),
                    SizedBox(
                      width: math.min(
                        300,
                        MediaQuery.sizeOf(context).width * 0.78,
                      ),
                      child: _NewsCard(
                        article: article,
                        onTap: widget.onArticleTap == null
                            ? null
                            : () => widget.onArticleTap!(article),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          ...visibleArticles.map(
            (article) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _NewsCard(
                article: article,
                onTap: widget.onArticleTap == null
                    ? null
                    : () => widget.onArticleTap!(article),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.newspaper_outlined, size: 38, color: AppColors.secondary),
          SizedBox(height: 12),
          Text(
            'No news available yet',
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Check back later for team announcements and updates.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class NewsArticle {
  final String category;
  final String title;
  final String description;
  final String date;
  final IconData icon;
  final String? imageUrl;

  const NewsArticle({
    required this.category,
    required this.title,
    required this.description,
    required this.date,
    this.icon = Icons.newspaper_outlined,
    this.imageUrl,
  });
}

class _NewsCard extends StatelessWidget {
  final NewsArticle article;
  final VoidCallback? onTap;

  const _NewsCard({required this.article, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
                child: SizedBox(
                  height: 155,
                  width: double.infinity,
                  child:
                      article.imageUrl != null && article.imageUrl!.isNotEmpty
                      ? SkeletonNetworkImage(
                          article.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        )
                      : _imagePlaceholder(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            article.category.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.article_outlined,
                          color: AppColors.secondary,
                          size: 16,
                        ),
                      ],
                    ),

                    const SizedBox(height: 11),

                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      article.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Divider(color: AppColors.outlineVariant, height: 1),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.secondary,
                          size: 14,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            article.date,
                            style: TextStyle(
                              color: AppColors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Text(
                          'Read more',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.primary,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.sports_basketball_outlined,
            color: AppColors.secondary,
            size: 55,
          ),
          Positioned(
            bottom: 12,
            right: 14,
            child: Icon(
              article.icon,
              color: AppColors.primary.withValues(alpha: 0.65),
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}
