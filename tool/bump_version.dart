// Moves the app to its next version in pubspec.yaml.
//
//   dart run tool/bump_version.dart patch   # 1.0.0+3 -> 1.0.1+4  (fixes)
//   dart run tool/bump_version.dart minor   # 1.0.0+3 -> 1.1.0+4  (new features)
//   dart run tool/bump_version.dart major   # 1.0.0+3 -> 2.0.0+4  (very big change)
//   dart run tool/bump_version.dart build   # 1.0.0+3 -> 1.0.0+4  (same version, new upload)
//
// The build number after "+" always goes up by one: the App Store and
// Google Play refuse an upload whose build number isn't higher than the last.
import 'dart:io';

void main(List<String> args) {
  const parts = ['major', 'minor', 'patch', 'build'];
  if (args.length != 1 || !parts.contains(args.first)) {
    stderr.writeln('Usage: dart run tool/bump_version.dart <${parts.join('|')}>');
    exit(64);
  }

  final file = File('pubspec.yaml');
  if (!file.existsSync()) {
    stderr.writeln('Run this from the app folder (apps/mobile).');
    exit(66);
  }

  final pubspec = file.readAsStringSync();
  final line = RegExp(r'^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$', multiLine: true);
  final match = line.firstMatch(pubspec);
  if (match == null) {
    stderr.writeln('pubspec.yaml needs a line like "version: 1.0.0+3".');
    exit(65);
  }

  var major = int.parse(match[1]!);
  var minor = int.parse(match[2]!);
  var patch = int.parse(match[3]!);
  final build = int.parse(match[4]!) + 1;

  switch (args.first) {
    case 'major':
      major++;
      minor = 0;
      patch = 0;
    case 'minor':
      minor++;
      patch = 0;
    case 'patch':
      patch++;
  }

  final old = '${match[1]}.${match[2]}.${match[3]}+${match[4]}';
  final next = '$major.$minor.$patch+$build';
  file.writeAsStringSync(pubspec.replaceFirst(line, 'version: $next'));
  stdout.writeln('Version $old -> $next');
  stdout.writeln('Add a "## $major.$minor.$patch" section to CHANGELOG.md.');
}
