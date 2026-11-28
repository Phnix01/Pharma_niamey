"""Construit assets/data/quartiers.json depuis pharmacies_live.json (relevé brut, fiches d'exemple comprises :
C-24 CA3 se calcule sur le relevé brut, ce qui rend le référentiel prudent).
Usage : python -I referentiel.py <pharmacies_live.json> <quartiers.json>
"""
import json, sys, unicodedata, re, collections

def cle(s):
    s = unicodedata.normalize("NFD", s.lower())
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    s = re.sub(r"[-_'’]", " ", s)
    return re.sub(r"\s+", " ", s).strip()

ROM = {"I": 1, "II": 2, "III": 3, "IV": 4, "V": 5}
def commune(v):
    if not isinstance(v, str):
        return None
    t = v.strip().replace("|", "I").upper()
    t = re.sub(r"^NIAMEY\s+", "", t)
    if t in ROM: return ROM[t]
    if t in {"1", "2", "3", "4", "5"}: return int(t)
    return None

# Regroupements d'alias de C-07 CA2 (clé canonique -> variantes).
ALIAS = {
    "banifandou": ["banifondou", "banifondu"],
    "gamkaley": ["gamkalley", "gamkalle"],
    "lazaret": ["lazeret"],
    "ryad": ["riyad"],
    "lacouroussou": ["lacroussou"],
    "kalley plateau": [],
    "reference": ["references", "hopital de references", "hopital de reference"],
    "route oullam": ["route ouallam"],
    "nordire": ["nodire"],
}
# Formes d'affichage (accents seulement là où les données en portent une variante, ou fixés par C-07).
AFFICHAGE = {
    "reference": "Référence", "poudriere": "Poudrière", "aeroport": "Aéroport", "talladje": "Talladjé",
    "nouveau marche": "Nouveau Marché", "grand marche": "Grand Marché", "route filingue": "Route Filingué",
    "liberte": "Liberté", "college mariama": "Collège Mariama", "maison economique": "Maison Économique",
    "chateau 8": "Château 8", "cite deputes": "Cité Députés", "cite du progres": "Cité du Progrès",
    "cite faycal": "Cité Fayçal", "cite renaissance": "Cité Renaissance", "cite satu": "Cité SATU",
    "cite asecna": "Cité ASECNA", "cite airtel": "Cité Airtel", "cite caisse": "Cité Caisse",
    "cite chinoise": "Cité Chinoise", "sonuci": "SONUCI", "tenere": "Ténéré", "kalley plateau": "Kalley Plateau",
    "kalley est": "Kalley Est", "kalley nord": "Kalley Nord", "kalley sud": "Kalley Sud", "issa beri": "Issa Beri",
    "dar es salam": "Dar Es Salam", "niamey 2000": "Niamey 2000", "banifandou": "Banifandou",
    "banifandou 2": "Banifandou 2", "gamkaley": "Gamkaley", "ryad": "Ryad",
}
PARTICULES = {"de", "la", "du", "des"}
def titre(k):
    mots = k.split(" ")
    return " ".join(m if (i and m in PARTICULES) else m[:1].upper() + m[1:] for i, m in enumerate(mots))

donnees = json.load(open(sys.argv[1], encoding="utf-8"))
vers_canon = {}
for canon, variantes in ALIAS.items():
    vers_canon[canon] = canon
    for v in variantes:
        vers_canon[v] = canon

libelles = set()
communes = collections.defaultdict(set)
for liste in donnees.values():
    for fiche in liste:
        q = next((v for k, v in fiche.items() if cle(k) in ("quartier", "quartie")), None)
        c = next((v for k, v in fiche.items() if cle(k) in ("commune", "commmune")), None)
        if not isinstance(q, str) or not q.strip():
            continue
        libelles.add(q)
        k = vers_canon.get(cle(q), cle(q))
        n = commune(c)
        communes[k]
        if n:
            communes[k].add(n)

sortie = []
for k in sorted(communes, key=lambda x: cle(AFFICHAGE.get(x, titre(x)))):
    alias = sorted({k, *[v for v, c in vers_canon.items() if c == k]})
    sortie.append({"nom": AFFICHAGE.get(k, titre(k)), "alias": alias, "communes": sorted(communes[k])})

doc = {
    "format": 1,
    "note": "Référentiel initial construit le 2026-11-28 depuis le relevé brut du 28/11 (96 libellés distincts, fiches d’exemple comprises). À faire valider par une personne de Niamey (C-24 CA1).",
    "valide_par": None,
    "valide_le": None,
    "libelles_releves": len(libelles),
    "quartiers": sortie,
}
with open(sys.argv[2], "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, indent=1)
    f.write("\n")
print(len(libelles), "libellés,", len(sortie), "quartiers")
for e in sortie:
    if len(e["communes"]) != 1:
        print("  partagé ou sans commune :", e["nom"], e["communes"])
