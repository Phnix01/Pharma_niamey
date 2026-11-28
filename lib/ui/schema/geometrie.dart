// Lot A (après G0). Géométrie du schéma, copiée telle quelle de DESIGN.md § 3.3 par le lot F.
// Repère normalisé 0..1 (x vers l'est, y vers le sud). D'après Wikimedia Commons (DerBorg, CC BY-SA 3.0), simplifié.
// Les sommets partagés par deux communes sont identiques au millième près : les limites coïncident.
// Schéma, pas une carte : à faire valider par une personne de Niamey (C-04 CA5, DESIGN § 3.9).

import 'dart:ui' show Offset;

const schemaCommunes = <String, List<Offset>>{
  '1': [Offset(0.047, 0.429), Offset(0.014, 0.375), Offset(0.000, 0.300), Offset(0.000, 0.270), Offset(0.006, 0.244), Offset(0.044, 0.194), Offset(0.091, 0.160), Offset(0.118, 0.117), Offset(0.182, 0.115), Offset(0.229, 0.088), Offset(0.298, 0.029), Offset(0.402, 0.004), Offset(0.405, 0.130), Offset(0.416, 0.180), Offset(0.382, 0.185), Offset(0.382, 0.210), Offset(0.297, 0.207), Offset(0.295, 0.250), Offset(0.408, 0.272), Offset(0.395, 0.330), Offset(0.336, 0.342), Offset(0.327, 0.460), Offset(0.303, 0.541), Offset(0.217, 0.466), Offset(0.164, 0.442)],
  '2': [Offset(0.402, 0.004), Offset(0.514, 0.000), Offset(0.693, 0.135), Offset(0.639, 0.172), Offset(0.659, 0.201), Offset(0.593, 0.224), Offset(0.479, 0.415), Offset(0.421, 0.442), Offset(0.425, 0.465), Offset(0.356, 0.572), Offset(0.303, 0.541), Offset(0.327, 0.460), Offset(0.336, 0.342), Offset(0.395, 0.330), Offset(0.408, 0.272), Offset(0.295, 0.250), Offset(0.297, 0.207), Offset(0.382, 0.210), Offset(0.382, 0.185), Offset(0.416, 0.180), Offset(0.405, 0.130)],
  '3': [Offset(0.693, 0.135), Offset(0.836, 0.355), Offset(0.734, 0.357), Offset(0.633, 0.442), Offset(0.681, 0.505), Offset(0.577, 0.573), Offset(0.497, 0.519), Offset(0.408, 0.611), Offset(0.390, 0.592), Offset(0.356, 0.572), Offset(0.425, 0.465), Offset(0.421, 0.442), Offset(0.479, 0.415), Offset(0.593, 0.224), Offset(0.659, 0.201), Offset(0.639, 0.172)],
  '4': [Offset(0.836, 0.355), Offset(0.876, 0.445), Offset(0.911, 0.540), Offset(0.981, 0.684), Offset(0.997, 0.763), Offset(1.000, 0.926), Offset(0.960, 0.991), Offset(0.770, 1.000), Offset(0.712, 0.973), Offset(0.625, 0.969), Offset(0.601, 0.952), Offset(0.577, 0.826), Offset(0.547, 0.754), Offset(0.408, 0.611), Offset(0.497, 0.519), Offset(0.577, 0.573), Offset(0.681, 0.505), Offset(0.633, 0.442), Offset(0.734, 0.357)],
  '5': [Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.572, 0.968), Offset(0.488, 0.962), Offset(0.454, 0.952), Offset(0.346, 0.878), Offset(0.266, 0.856), Offset(0.215, 0.795), Offset(0.171, 0.731), Offset(0.107, 0.618), Offset(0.102, 0.592)],
};

// Ligne médiane du Niger, d'amont (ouest, hors cadre) en aval (sud-sud-est, hors cadre).
// Ces points sont aussi les sommets des communes posés sur le fleuve.
const schemaFleuvePolyligne = <Offset>[Offset(-0.068, 0.385), Offset(0.004, 0.400), Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.629, 1.005), Offset(0.657, 1.080)];

// Le même fleuve en DEUX courbes de Bézier cubiques continues (7 points), pour le morphing du splash (MOTION.md § 2.4).
// Écart maximal avec la ligne médiane : 0,014, soit 4,5 dp sur 328 dp, moins que la demi-largeur du fleuve (7,5 dp).
// C'est cette forme qu'on DESSINE, sur le schéma comme au splash.
const schemaFleuveBezier = <Offset>[
  Offset(-0.068, 0.385), Offset(0.037, 0.422), Offset(0.206, 0.419), Offset(0.423, 0.623),
  Offset(0.652, 0.836), Offset(0.522, 0.841), Offset(0.657, 1.080),
];

// Plaque : centre (x, y). Effectif : centre horizontal cx, ligne de base 33 dp sous le centre de la plaque.
const schemaAncres = <String, (double x, double y, double cx)>{
  '1': (0.187, 0.190, 0.187),
  '2': (0.461, 0.110, 0.445),
  '3': (0.655, 0.245, 0.633),
  '4': (0.794, 0.620, 0.794),
  '5': (0.318, 0.640, 0.318),
};

// Le mot « Niger » : centré au milieu du segment schemaFleuvePolyligne[4] → [6], tourné selon ce segment.
