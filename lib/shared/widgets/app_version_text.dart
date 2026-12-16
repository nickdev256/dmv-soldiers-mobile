import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Shows the installed app version, e.g. "Version 1.0.0 (3)".
///
/// The numbers come from the `version:` line in pubspec.yaml, so they are
/// always the ones in the build. Shows nothing until they have been read.
class AppVersionText extends StatelessWidget {
  const AppVersionText({super.key, this.style});

  final TextStyle? style;

  /// Read once and reused, so the text doesn't flicker when the screen
  /// rebuilds.
  static final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  /// "1.0.0+3" in pubspec.yaml reads as "Version 1.0.0 (3)".
  static String label(String version, String buildNumber) =>
      buildNumber.isEmpty || buildNumber == version
          ? 'Version $version'
          : 'Version $version ($buildNumber)';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        return Text(
          label(info.version, info.buildNumber),
          textAlign: TextAlign.center,
          style: style ?? Theme.of(context).textTheme.bodySmall,
        );
      },
    );
  }
}
