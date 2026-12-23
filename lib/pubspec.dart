import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

import 'logging_manager.dart';

class Pubspec {
  final String name;
  final String? appDisplayName;
  final String? author;
  final String? identifier;
  final List<String>? languages;
  final String? msixIdentityName;
  final String? msixPublisher;
  final String? msixIconPath;
  final String? msixCapabilities;
  final Version version;

  /// Whether the project depends on `slang` for its translations.
  final bool usesSlang;

  static late Pubspec instance;

  Pubspec._({
    required this.name,
    required this.appDisplayName,
    required this.author,
    required this.identifier,
    required this.languages,
    required this.msixIdentityName,
    required this.msixPublisher,
    required this.msixIconPath,
    required this.msixCapabilities,
    required this.version,
    required this.usesSlang,
  }) {
    instance = this;
  }

  factory Pubspec({required String pubspecString}) {
    final YamlMap pubspec = loadYaml(pubspecString);

    if (!pubspec.containsKey('flutter_app_builder')) {
      log.e(
        'Unable to load our configs from pubspec; has the flutter_app_builder section been populated?',
      );
      exit(1);
    }

    final YamlMap builderYaml = pubspec['flutter_app_builder'];

    final languages = (builderYaml['languages'] as YamlList?)
        ?.map((e) => e.toString())
        .toList();

    return Pubspec._(
      name: pubspec['name'],
      appDisplayName: builderYaml['app_display_name'],
      author: builderYaml['author'],
      identifier: builderYaml['identifier'],
      languages: languages,
      msixIdentityName: builderYaml['msix_identity_name'],
      msixPublisher: builderYaml['msix_publisher'],
      msixIconPath: builderYaml['msix_icon_path'],
      msixCapabilities: builderYaml['msix_capabilities'],
      version: Version.parse(pubspec['version']),
      usesSlang: _hasDependency(pubspec, 'slang'),
    );
  }

  /// Whether [package] is listed under `dependencies` or `dev_dependencies`.
  static bool _hasDependency(YamlMap pubspec, String package) {
    return ['dependencies', 'dev_dependencies'].any((section) {
      final YamlMap? packages = pubspec[section];
      return packages?.containsKey(package) ?? false;
    });
  }
}
