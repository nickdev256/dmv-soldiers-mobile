
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';

class HighlightsSection extends StatefulWidget {
  const HighlightsSection({
    super.key,
    this.onViewAll,
    this.onPhotosTap,
    this.highlights = const [],
  });

  final VoidCallback? onViewAll;
  final VoidCallback? onPhotosTap;
  final List<GameHighlight> highlights;

  @override
  State<HighlightsSection> createState() => _HighlightsSectionState();
}

class _HighlightsSectionState extends State<HighlightsSection> {
  bool _showAll = false;

  Future<void> _openVideo(String? url) async {
    if (url == null || url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video link has not been added yet.'),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        !uri.hasScheme ||
        !['http', 'https'].contains(uri.scheme)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid video link.')),
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open video.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open video.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleHighlights = _showAll
        ? widget.highlights
        : widget.highlights.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Game Highlights',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: widget.onViewAll ??
                      () {
                    setState(() {
                      _showAll = !_showAll;
                    });
                  },
              child: Text(
                _showAll ? 'Show less' : 'View all',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _MediaCategoryCard(
                icon: Icons.photo_library_outlined,
                title: 'Photo Gallery',
                subtitle: 'Moments from the court',
                onTap: widget.onPhotosTap ??
                        () => _showMessage('Photo gallery is not connected yet.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MediaCategoryCard(
                icon: Icons.play_circle_outline,
                title: 'Video Highlights',
                subtitle: 'Watch memorable plays',
                onTap: () {
                  if (widget.highlights.any((item) =>
                  item.type == HighlightType.video)) {
                    setState(() {
                      _showAll = true;
                    });
                  } else {
                    _showMessage('No videos have been published yet.');
                  }
                },
              ),
            ),
          ],
        ),

        if (widget.highlights.isNotEmpty) ...[
          const SizedBox(height: 20),

          const Text(
            'Latest Moments',
            style: TextStyle(
              color: AppColors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          GridView.builder(
            itemCount: visibleHighlights.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = visibleHighlights[index];

              return _HighlightItem(
                highlight: item,
                onTap: () {
                  if (item.type == HighlightType.video) {
                    _openVideo(item.videoUrl);
                  } else {
                    _showMessage(
                      'Connect this item to the photo gallery screen.',
                    );
                  }
                },
              );
            },
          ),
        ] else ...[
          const SizedBox(height: 16),
          _emptyState(),
        ],
      ],
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.video_library_outlined,
            color: AppColors.secondary,
            size: 36,
          ),
          SizedBox(height: 10),
          Text(
            'Highlights coming soon',
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Game photos and video highlights will appear here when published.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

enum HighlightType {
  photo,
  video,
}

class GameHighlight {
  final String title;
  final String description;
  final String? imageUrl;
  final String? videoUrl;
  final HighlightType type;

  const GameHighlight({
    required this.title,
    required this.description,
    required this.type,
    this.imageUrl,
    this.videoUrl,
  });
}

class _MediaCategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MediaCategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 145,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 23,
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightItem extends StatelessWidget {
  final GameHighlight highlight;
  final VoidCallback onTap;

  const _HighlightItem({
    required this.highlight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isVideo = highlight.type == HighlightType.video;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (highlight.imageUrl != null &&
                        highlight.imageUrl!.isNotEmpty)
                      Image.network(
                        highlight.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    else
                      _placeholder(),

                    if (isVideo)
                      Container(
                        color: Colors.black.withValues(alpha: 0.15),
                        child: const Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 42,
                          ),
                        ),
                      ),

                    Positioned(
                      top: 9,
                      left: 9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          isVideo ? 'VIDEO' : 'PHOTO',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      highlight.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      highlight.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                      ),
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

  Widget _placeholder() {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.10),
      child: Icon(
        highlight.type == HighlightType.video
            ? Icons.play_circle_outline
            : Icons.photo_outlined,
        color: AppColors.secondary,
        size: 42,
      ),
    );
  }
}
