"""Produit les instances statiques Overpass 400, 600, 800 en sous-ensemble (D-20).

Usage : python -I instancier.py <Overpass[wght].ttf> <dossier_sortie>
"""
import sys
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools import subset

SOURCE = Path(sys.argv[1])
SORTIE = Path(sys.argv[2])
SORTIE.mkdir(parents=True, exist_ok=True)

GRAISSES = {400: "Regular", 600: "SemiBold", 800: "ExtraBold"}

# Latin de base, Latin-1, Latin étendu A et B, lettres haoussa et zarma (DESIGN § 2.2),
# ponctuation française et typographique.
UNICODES = (
    list(range(0x20, 0x7F))
    + list(range(0xA0, 0x100))
    + list(range(0x100, 0x180))
    + list(range(0x180, 0x250))
    + [0x0253, 0x0257, 0x0272, 0x0259, 0x025B, 0x0254]  # ɓ ɗ ɲ ə ɛ ɔ
    + [0x2009, 0x200A, 0x202F, 0x2010, 0x2011, 0x2012, 0x2013, 0x2014,
       0x2018, 0x2019, 0x201A, 0x201C, 0x201D, 0x201E, 0x2022, 0x2026,
       0x2039, 0x203A, 0x2044, 0x20AC, 0x2116, 0x2122, 0x2190, 0x2192, 0x2212]
)

for poids, nom in GRAISSES.items():
    police = TTFont(SOURCE)
    instance = instantiateVariableFont(police, {"wght": poids}, updateFontNames=True)
    options = subset.Options()
    options.layout_features = ["*"]  # garde tnum, case, kern, locl, ccmp, mark…
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.notdef_outline = True
    options.glyph_names = False
    options.hinting = False
    options.drop_tables += ["DSIG"]
    sous = subset.Subsetter(options=options)
    sous.populate(unicodes=UNICODES)
    sous.subset(instance)
    chemin = SORTIE / f"Overpass-{nom}.ttf"
    instance.save(chemin)
    verif = TTFont(chemin)
    cmap = verif.getBestCmap()
    gsub = verif["GSUB"].table.FeatureList.FeatureRecord if "GSUB" in verif else []
    tags = sorted({r.FeatureTag for r in gsub})
    manquants = [hex(u) for u in (0x0253, 0x0257, 0x0199, 0x01B4, 0x014B, 0x0272, 0x00A0, 0x202F, 0x2019, 0x00AB) if u not in cmap]
    print(f"{chemin.name}: {chemin.stat().st_size} octets, usWeightClass={verif['OS/2'].usWeightClass}, "
          f"fvar={'fvar' in verif}, glyphes={len(verif.getGlyphOrder())}, features={','.join(tags)}, manquants={manquants}")
