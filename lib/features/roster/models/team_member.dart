/// Where a player lines up. Used for the roster filter.
enum Position {
  guard('Guard', 'G'),
  forward('Forward', 'F'),
  center('Center', 'C');

  const Position(this.label, this.short);

  final String label;
  final String short;
}

/// A player or coach on the DMV Soldiers roster. Fill these from Supabase.
class TeamMember {
  const TeamMember({
    required this.name,
    this.number,
    this.position,
    this.role,
    this.photoUrl,
    this.height,
    this.hometown,
    this.college,
    this.bio,
    this.pointsPerGame,
    this.reboundsPerGame,
    this.assistsPerGame,
  });

  final String name;

  /// Jersey number (players only).
  final int? number;

  /// Players only.
  final Position? position;

  /// Staff title, e.g. "Head Coach" (coaches only).
  final String? role;

  final String? photoUrl;

  /// Height as fans read it, e.g. `6'4"`.
  final String? height;
  final String? hometown;

  /// College or previous team.
  final String? college;
  final String? bio;

  final double? pointsPerGame;
  final double? reboundsPerGame;
  final double? assistsPerGame;

  bool get isPlayer => role == null;

  bool get hasStats =>
      pointsPerGame != null ||
      reboundsPerGame != null ||
      assistsPerGame != null;

  /// "DK" for Dave Kwagala.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join().toUpperCase();
  }
}
