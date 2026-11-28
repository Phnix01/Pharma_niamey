// D-21 : chaque icône de PnIcones existe dans la police embarquée PnSymboles (lecture de la table cmap).

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ui/icones.dart';

/// Points de code d'une police TrueType (sous-tables cmap de format 4 et 12).
Set<int> pointsDeCode(Uint8List o) {
  final b = ByteData.sublistView(o);
  final n = b.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < n; i++) {
    final r = 12 + 16 * i;
    if (String.fromCharCodes(o.sublist(r, r + 4)) == 'cmap') cmap = b.getUint32(r + 8);
  }
  final codes = <int>{};
  final nb = b.getUint16(cmap + 2);
  for (var i = 0; i < nb; i++) {
    final t = cmap + b.getUint32(cmap + 4 + 8 * i + 4);
    switch (b.getUint16(t)) {
      case 4:
        final seg = b.getUint16(t + 6) ~/ 2;
        for (var s = 0; s < seg; s++) {
          final fin = b.getUint16(t + 14 + 2 * s), debut = b.getUint16(t + 16 + 2 * seg + 2 * s);
          for (var c = debut; c <= fin && c != 0xFFFF; c++) {
            codes.add(c);
          }
        }
      case 12:
        final ng = b.getUint32(t + 12);
        for (var g = 0; g < ng; g++) {
          for (var c = b.getUint32(t + 16 + 12 * g); c <= b.getUint32(t + 20 + 12 * g); c++) {
            codes.add(c);
          }
        }
    }
  }
  return codes;
}

void main() {
  test('toutes les icônes sont dans PnSymboles.ttf', () {
    final codes = pointsDeCode(File('assets/fonts/PnSymboles.ttf').readAsBytesSync());
    for (final i in PnIcones.toutes) {
      expect(i.fontFamily, 'PnSymboles');
      expect(codes, contains(i.codePoint), reason: '0x${i.codePoint.toRadixString(16)} absent de la police');
    }
  });

  test('Overpass contient les lettres haoussa et zarma et les insécables', () {
    for (final f in ['Regular', 'SemiBold', 'ExtraBold']) {
      final codes = pointsDeCode(File('assets/fonts/Overpass-$f.ttf').readAsBytesSync());
      for (final c in [0x0253, 0x0257, 0x0199, 0x01B4, 0x014B, 0x0272, 0x00A0, 0x202F, 0x2019, 0x00AB, 0x00BB]) {
        expect(codes, contains(c), reason: 'Overpass-$f : U+${c.toRadixString(16)}');
      }
    }
  });
}
