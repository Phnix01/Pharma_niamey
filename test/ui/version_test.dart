// La version affichée dans « À propos » suit pubspec.yaml (versionName et versionCode Android en viennent, D-33).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/plateforme/version.dart';

void main() {
  test('version.dart = pubspec.yaml', () {
    final m = RegExp(r'^version:\s*([\d.]+)\+(\d+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    expect(versionApplication, m[1]);
    expect(numeroCompilation, int.parse(m[2]!));
  });
}
