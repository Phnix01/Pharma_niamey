"""Produit assets/fonts/PnSymboles.ttf : sous-ensemble de Material Symbols Rounded (Google, Apache 2.0).

Pourquoi pas le paquet material_symbols_icons (D-21) : il déclare trois polices variables (Outlined 10,6 Mo,
Rounded 15 Mo, Sharp 8,8 Mo). L'élagage d'icônes de Flutter ne réduit que les familles dont une icône est
utilisée : Outlined et Sharp partiraient entières dans l'APK release (environ 19 Mo). Ce sous-ensemble garde
l'intention de D-21 : famille Rounded, graisse 500, grade 0, taille optique 24, axe FILL conservé
(seule « call » est pleine).

Source : github.com/google/material-design-icons, variablefont/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf
et son fichier .codepoints.

Usage (fonttools 4.55.3 dans un environnement jetable) :
  python -I tool/polices/sous_ensemble_icones.py <police.ttf> <fichier.codepoints> assets/fonts/PnSymboles.ttf

Pour ajouter une icône : l'ajouter à ICONES, relancer, puis ajouter la constante dans lib/ui/icones.dart
(le test test/ui/icones_test.dart vérifie que chaque constante existe dans la police).
"""
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ICONES = [
    # DESIGN § 2.7
    "call", "search", "arrow_back", "more_vert", "chat", "flag", "close", "expand_more",
    "info", "cloud_off", "history", "travel_explore", "share", "content_copy", "check", "chevron_right",
    # Réserve pour les lots (menu, notifications, liens sortants)
    "notifications", "notifications_off", "open_in_new", "sms",
]

source, fichier_codes, sortie = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
codes = {}
for ligne in fichier_codes.read_text(encoding="utf-8").splitlines():
    nom, _, hexa = ligne.partition(" ")
    codes.setdefault(nom, int(hexa, 16))

manquantes = [n for n in ICONES if n not in codes]
if manquantes:
    sys.exit(f"Icônes absentes du fichier de codes : {manquantes}")

police = TTFont(source)

options = subset.Options()
options.layout_features = []      # pas de ligatures : on appelle les icônes par leur point de code
options.notdef_outline = True
options.name_IDs = ["*"]
options.hinting = False
sous = subset.Subsetter(options=options)
sous.populate(unicodes=[codes[n] for n in ICONES])
sous.subset(police)
# Instanciation après le sous-ensemble : graisse 500, grade 0, taille optique 24 ; FILL reste variable.
police = instantiateVariableFont(police, {"wght": 500, "GRAD": 0, "opsz": 24})
sortie.parent.mkdir(parents=True, exist_ok=True)
police.save(sortie)

verif = TTFont(sortie)
cmap = verif.getBestCmap()
axes = [a.axisTag for a in verif["fvar"].axes] if "fvar" in verif else []
print(f"{sortie.name} : {sortie.stat().st_size} octets, axes {axes}, {len(cmap)} points de code")
for n in ICONES:
    print(f"  {n} = 0x{codes[n]:04x}{'' if codes[n] in cmap else '  ABSENT'}")
