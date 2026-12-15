/// A team sponsor or partner, managed from the CMS.
class Sponsor {
  const Sponsor({
    required this.name,
    required this.tier,
    this.blurb,
    this.logoUrl,
    this.websiteUrl,
  });

  final String name;

  /// e.g. "Official Partner", "Community Partner".
  final String tier;
  final String? blurb;
  final String? logoUrl;
  final String? websiteUrl;

  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }
}
